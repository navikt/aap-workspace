#!/usr/bin/env python3
"""Convert a schema-only pg_dump SQL file to Mermaid ER Markdown."""

import argparse
import os
import re
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path


@dataclass
class Column:
    name: str
    type_name: str
    line: int
    not_null: bool = False
    pk: bool = False
    uk: bool = False
    fk: bool = False
    indexes: list = field(default_factory=list)
    includes: list = field(default_factory=list)


@dataclass
class Table:
    name: str
    schema: str
    line: int
    columns: dict = field(default_factory=dict)
    pk: list = field(default_factory=list)
    unique: list = field(default_factory=list)


@dataclass
class ForeignKey:
    name: str
    table: str
    columns: list
    ref_table: str
    ref_columns: list
    line: int


@dataclass
class Index:
    name: str
    table: str
    method: str
    keys: str
    include: str
    unique: bool
    line: int
    statement: str = ""
    constraint_kind: str = ""


class ParseError(Exception):
    pass


IDENT = r'(?:"(?:[^"]|"")*"|[A-Za-z_][A-Za-z_0-9$]*)'
QUALIFIED = rf'({IDENT})(?:\s*\.\s*({IDENT}))?'


def ident_value(token):
    token = token.strip()
    if token.startswith('"'):
        return token[1:-1].replace('""', '"')
    return token.lower()


def identifier_at(text, pos):
    match = re.match(IDENT, text[pos:])
    if not match:
        raise ValueError(f"expected identifier near {text[pos:pos + 40]!r}")
    end = pos + match.end()
    return ident_value(match.group()), end


def split_top_level(text, delimiter=','):
    parts = []
    start = 0
    depth = 0
    quote = None
    i = 0
    while i < len(text):
        ch = text[i]
        if quote:
            if ch == quote:
                if quote == "'" and i + 1 < len(text) and text[i + 1] == quote:
                    i += 2
                    continue
                if quote == '"' and i + 1 < len(text) and text[i + 1] == quote:
                    i += 2
                    continue
                quote = None
        elif ch in "'\"":
            quote = ch
        elif ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
            if depth < 0:
                raise ValueError("unbalanced parentheses")
        elif ch == delimiter and depth == 0:
            parts.append(text[start:i].strip())
            start = i + 1
        i += 1
    if quote or depth:
        raise ValueError("unterminated quote or parentheses")
    final = text[start:].strip()
    if final:
        parts.append(final)
    return parts


def parenthesized(text, pos):
    while pos < len(text) and text[pos].isspace():
        pos += 1
    if pos >= len(text) or text[pos] != '(':
        raise ValueError("expected parenthesized list")
    start, depth, quote, i = pos + 1, 1, None, pos + 1
    while i < len(text):
        ch = text[i]
        if quote:
            if ch == quote:
                if i + 1 < len(text) and text[i + 1] == quote:
                    i += 2
                    continue
                quote = None
        elif ch in "'\"":
            quote = ch
        elif ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
            if depth == 0:
                return text[start:i], i + 1
        i += 1
    raise ValueError("unclosed parenthesized expression")


def source_statements(text):
    """Yield SQL statements and their starting line, respecting SQL quoting."""
    start = 0
    i = 0
    line = 1
    start_line = 1
    quote = None
    dollar = None
    line_comment = False
    block_depth = 0
    while i < len(text):
        ch = text[i]
        nxt = text[i + 1] if i + 1 < len(text) else ''
        if line_comment:
            if ch == '\n':
                line_comment = False
        elif block_depth:
            if ch == '/' and nxt == '*':
                block_depth += 1
                i += 1
            elif ch == '*' and nxt == '/':
                block_depth -= 1
                i += 1
        elif dollar:
            if text.startswith(dollar, i):
                i += len(dollar) - 1
                dollar = None
        elif quote:
            if ch == quote:
                if nxt == quote:
                    i += 1
                else:
                    quote = None
        elif ch == '-' and nxt == '-':
            line_comment = True
            i += 1
        elif ch == '/' and nxt == '*':
            block_depth = 1
            i += 1
        elif ch in "'\"":
            quote = ch
        elif ch == '$':
            match = re.match(r'\$[A-Za-z_0-9]*\$', text[i:])
            if match:
                dollar = match.group()
                i += len(dollar) - 1
        elif ch == ';':
            statement = text[start:i + 1].strip()
            if statement:
                yield statement, start_line
            start = i + 1
            start_line = line
        if ch == '\n':
            line += 1
            if not text[start:i + 1].strip():
                start_line = line
        i += 1
    trailing = text[start:].strip()
    if trailing:
        yield trailing, start_line


def normalize_type(decl):
    raw = decl.strip().lower()
    raw = re.sub(r'\s+', ' ', raw)
    raw = re.sub(r'\s*\[\s*\]', '[]', raw)
    timestamp = re.match(r'^timestamp(?:\s*\([^)]*\))?(?:\s+(with|without) time zone)?(?:\[\])?', raw)
    if timestamp:
        return 'timestamptz' if timestamp.group(1) == 'with' else 'timestamp'
    time_type = re.match(r'^time(?:\s*\([^)]*\))?(?:\s+(with|without) time zone)?(?:\[\])?', raw)
    if time_type:
        return 'timetz' if time_type.group(1) == 'with' else 'time'
    mappings = {
        'character varying': 'varchar', 'varchar': 'varchar',
        'text[]': 'text', 'character[]': 'varchar', 'varchar[]': 'varchar',
        'smallint': 'smallint', 'integer': 'integer', 'bigint': 'bigint',
        'int2': 'smallint', 'int4': 'integer', 'int8': 'bigint',
        'boolean': 'boolean', 'bool': 'boolean', 'text': 'text', 'uuid': 'uuid',
        'date': 'date', 'daterange': 'daterange', 'json': 'json', 'jsonb': 'jsonb',
        'numeric': 'numeric', 'decimal': 'numeric', 'real': 'real', 'double precision': 'float',
        'bytea': 'bytea', 'interval': 'interval', 'inet': 'inet', 'cidr': 'cidr',
        'money': 'money', 'xml': 'xml',
    }
    for sql_type, mermaid_type in sorted(mappings.items(), key=lambda item: -len(item[0])):
        match = re.match(re.escape(sql_type) + r'(?:\s*\([^)]*\))?(?:\[\])?', raw)
        if match:
            rest = raw[match.end():].strip()
            return mermaid_type
    raise ValueError(f"unsupported column type in {decl!r}")


def qualified_name(text, pos=0):
    first, pos = identifier_at(text, pos)
    while pos < len(text) and text[pos].isspace():
        pos += 1
    if pos < len(text) and text[pos] == '.':
        second, pos = identifier_at(text, pos + 1)
        return first, second, pos
    return 'public', first, pos


def parse_column(entry, path, line):
    try:
        name, pos = identifier_at(entry, 0)
        rest = entry[pos:].strip()
        if not rest or re.match(r'(?i)(CONSTRAINT|PRIMARY|UNIQUE|FOREIGN|CHECK|EXCLUDE)\b', name):
            raise ValueError("not a column definition")
        # Column type ends at the first top-level constraint/default keyword.
        depth, quote, boundary = 0, None, len(rest)
        for m in re.finditer(r"\(|\)|'|\"|\b(?:COLLATE|CONSTRAINT|NOT\s+NULL|NULL|DEFAULT|GENERATED|IDENTITY|PRIMARY(?:\s+KEY)?|UNIQUE|REFERENCES|CHECK)\b", rest, re.I):
            token = m.group()
            if quote:
                if token == quote:
                    quote = None
                continue
            if token in ("'", '"'):
                quote = token
            elif token == '(':
                depth += 1
            elif token == ')':
                depth -= 1
            elif depth == 0 and token not in ('(', ')'):
                boundary = m.start()
                break
        type_decl = rest[:boundary].strip()
        trailing = rest[boundary:].strip()
        if re.match(r'(?is)^(?:CONSTRAINT\s+\S+\s+)?(?:PRIMARY(?:\s+KEY)?|UNIQUE|REFERENCES)\b', trailing):
            raise ValueError("inline PRIMARY, UNIQUE, and REFERENCES constraints are unsupported")
        return Column(
            name=name,
            type_name=normalize_type(type_decl),
            line=line,
            not_null=bool(re.search(r'(?is)\bNOT\s+NULL\b', trailing)),
        )
    except ValueError as exc:
        raise ParseError(f"{path}:{line}: unsupported CREATE TABLE column {entry!r}: {exc}") from exc


def parse_create_table(statement, path, line, tables):
    match = re.match(rf'(?is)^\s*CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?{QUALIFIED}\s*\(', statement)
    if not match:
        raise ParseError(f"{path}:{line}: unsupported CREATE TABLE statement")
    first, second = match.group(1), match.group(2)
    if second is None:
        schema, name = 'public', ident_value(first)
    else:
        schema, name = ident_value(first), ident_value(second)
    if schema != 'public':
        raise ParseError(f"{path}:{line}: unsupported schema {schema!r}; only public is supported")
    try:
        body, _ = parenthesized(statement, match.end() - 1)
    except ValueError as exc:
        raise ParseError(f"{path}:{line}: unsupported CREATE TABLE {name}: {exc}") from exc
    if name in tables:
        raise ParseError(f"{path}:{line}: duplicate table {name!r}")
    table = Table(name, schema, line)
    for entry in split_top_level(body):
        entry_line = line + statement[:statement.find(entry)].count('\n')
        if re.match(rf'(?is)^\s*(?:CONSTRAINT\s+{IDENT}\s+)?(?:PRIMARY\s+KEY|UNIQUE|FOREIGN\s+KEY|CHECK|EXCLUDE)\b', entry):
            # Inline table-level constraints are interpreted below where supported.
            constraint = re.match(rf'(?is)^\s*(?:CONSTRAINT\s+({IDENT})\s+)?(PRIMARY\s+KEY|UNIQUE|FOREIGN\s+KEY)\s*', entry)
            if not constraint:
                check = re.match(rf'(?is)^\s*(?:CONSTRAINT\s+{IDENT}\s+)?CHECK\s*', entry)
                if check:
                    try:
                        check_expr, end = parenthesized(entry, check.end())
                        if entry[end:].strip():
                            raise ValueError("unexpected text after CHECK expression")
                    except ValueError as exc:
                        raise ParseError(f"{path}:{entry_line}: unsupported CHECK constraint: {exc}") from exc
                    continue
                raise ParseError(f"{path}:{entry_line}: unsupported CREATE TABLE constraint {entry!r}")
            name_token, kind = constraint.group(1), re.sub(r'\s+', ' ', constraint.group(2).upper())
            try:
                cols_text, _ = parenthesized(entry, constraint.end())
                cols = [ident_value(c.strip()) for c in split_top_level(cols_text)]
            except ValueError as exc:
                raise ParseError(f"{path}:{entry_line}: unsupported CREATE TABLE constraint: {exc}") from exc
            if kind == 'PRIMARY KEY':
                table.pk = cols
            elif kind == 'UNIQUE':
                table.unique.append((ident_value(name_token) if name_token else '', cols))
            else:
                raise ParseError(f"{path}:{entry_line}: inline FOREIGN KEY unsupported; use a clear pg_dump ALTER TABLE form")
            continue
        column = parse_column(entry, path, entry_line)
        if column.name in table.columns:
            raise ParseError(f"{path}:{entry_line}: duplicate column {column.name!r} in {name}")
        table.columns[column.name] = column
    if not table.columns:
        raise ParseError(f"{path}:{line}: CREATE TABLE {name} has no parsed columns")
    tables[name] = table


def parse_constraint(statement, path, line, tables, foreign_keys, indexes):
    match = re.match(rf'(?is)^\s*ALTER\s+TABLE\s+(?:ONLY\s+)?{QUALIFIED}\s+ADD\s+CONSTRAINT\s+({IDENT})\s+(PRIMARY\s+KEY|UNIQUE|FOREIGN\s+KEY)\s*', statement)
    if not match:
        if re.match(r'(?is)^\s*ALTER\s+TABLE\b.*\bADD\s+CONSTRAINT\b', statement):
            exclusion = re.match(rf'(?is)^\s*ALTER\s+TABLE\s+(?:ONLY\s+)?{QUALIFIED}\s+ADD\s+CONSTRAINT\s+({IDENT})\s+EXCLUDE\b', statement)
            if exclusion:
                first, second = exclusion.group(1), exclusion.group(2)
                schema, table_name = (ident_value(first), ident_value(second)) if second else ('public', ident_value(first))
                name = ident_value(exclusion.group(3))
                if schema != 'public':
                    raise ParseError(f"{path}:{line}: unsupported schema {schema!r}; only public is supported")
                table = tables.get(table_name)
                if table is None:
                    raise ParseError(f"{path}:{line}: exclusion constraint {name!r} refers to unknown table {table_name!r}")
                try:
                    body_match = re.match(r'(?is)^\s*USING\s+({})\s*'.format(IDENT), statement[exclusion.end():])
                    if not body_match or ident_value(body_match.group(1)) != 'gist':
                        raise ValueError("EXCLUDE constraint must use USING gist")
                    body_start = exclusion.end() + body_match.end()
                    keys_text, pos = parenthesized(statement, body_start)
                    if statement[pos:].strip().rstrip(';').strip():
                        raise ValueError("unsupported text after EXCLUDE key list")
                    keys = split_top_level(keys_text)
                    indexed = []
                    for key in keys:
                        key_match = re.fullmatch(rf'\s*({IDENT})\s+WITH\s+(\S+)\s*', key, re.I)
                        if not key_match:
                            raise ValueError(f"unsupported EXCLUDE key {key!r}")
                        col = ident_value(key_match.group(1))
                        if col not in table.columns:
                            raise ValueError(f"unknown EXCLUDE column {col!r}")
                        table.columns[col].indexes.append(name)
                        indexed.append(f"{col} WITH {key_match.group(2)}")
                    if not indexed:
                        raise ValueError("empty EXCLUDE key list")
                    indexes.append(Index(name, table_name, 'gist', ', '.join(indexed), '', False, line, statement.strip(), 'EXCLUDE'))
                    return
                except ValueError as exc:
                    raise ParseError(f"{path}:{line}: unsupported EXCLUDE constraint {name!r}: {exc}") from exc
            raise ParseError(f"{path}:{line}: unsupported ALTER TABLE constraint: {statement[:160]}")
        return
    first, second, name_token, kind = match.group(1), match.group(2), match.group(3), re.sub(r'\s+', ' ', match.group(4).upper())
    schema = ident_value(first) if second else 'public'
    if schema != 'public':
        raise ParseError(f"{path}:{line}: unsupported schema {schema!r}; only public is supported")
    table_name = ident_value(second if second else first)
    name = ident_value(name_token)
    table = tables.get(table_name)
    if table is None:
        raise ParseError(f"{path}:{line}: constraint {name!r} refers to unknown table {table_name!r}")
    try:
        if kind in ('PRIMARY KEY', 'UNIQUE'):
            cols_text, _ = parenthesized(statement, match.end())
            cols = [ident_value(c.strip()) for c in split_top_level(cols_text)]
            if not cols or any(c not in table.columns for c in cols):
                raise ValueError(f"unknown or empty constraint columns {cols!r}")
            if kind == 'PRIMARY KEY':
                table.pk = cols
            else:
                table.unique.append((name, cols))
            for col in cols:
                table.columns[col].indexes.append(name)
            indexes.append(Index(name, table_name, 'btree', ', '.join(cols), '', kind == 'UNIQUE', line, statement.strip(), kind))
            return
        fk = re.match(rf'(?is)^\s*ALTER\s+TABLE\s+(?:ONLY\s+)?{QUALIFIED}\s+ADD\s+CONSTRAINT\s+{IDENT}\s+FOREIGN\s+KEY\s*', statement)
        local_text, pos = parenthesized(statement, fk.end())
        ref = re.search(rf'(?is)\bREFERENCES\s+{QUALIFIED}\s*', statement[pos:])
        if not ref:
            raise ValueError("FOREIGN KEY has no REFERENCES target")
        ref_first, ref_second = ref.group(1), ref.group(2)
        ref_schema = ident_value(ref_first) if ref_second else 'public'
        if ref_schema != 'public':
            raise ValueError(f"unsupported referenced schema {ref_schema!r}; only public is supported")
        ref_table = ident_value(ref_second if ref_second else ref_first)
        ref_pos = pos + ref.end()
        remote_text, _ = parenthesized(statement, ref_pos)
        local_cols = [ident_value(c.strip()) for c in split_top_level(local_text)]
        remote_cols = [ident_value(c.strip()) for c in split_top_level(remote_text)]
        if not local_cols or len(local_cols) != len(remote_cols):
            raise ValueError("FOREIGN KEY has empty or mismatched column lists")
        if any(c not in table.columns for c in local_cols):
            raise ValueError(f"unknown local FK column(s) {local_cols!r}")
        for col in local_cols:
            table.columns[col].fk = True
        foreign_keys.append(ForeignKey(name, table_name, local_cols, ref_table, remote_cols, line))
    except (ValueError, AttributeError) as exc:
        raise ParseError(f"{path}:{line}: unsupported FK/constraint {name!r}: {exc}") from exc


def parse_index(statement, path, line, tables, indexes):
    match = re.match(rf'(?is)^\s*CREATE\s+(UNIQUE\s+)?INDEX\s+(?:CONCURRENTLY\s+)?(?:IF\s+NOT\s+EXISTS\s+)?({IDENT})\s+ON\s+({IDENT})(?:\s*\.\s*({IDENT}))?\s+(?:USING\s+({IDENT})\s*)?', statement)
    if not match:
        raise ParseError(f"{path}:{line}: unsupported CREATE INDEX statement")
    unique = bool(match.group(1))
    name = ident_value(match.group(2))
    table_name = ident_value(match.group(4) if match.group(4) else match.group(3))
    schema = ident_value(match.group(3)) if match.group(4) else 'public'
    if schema != 'public':
        raise ParseError(f"{path}:{line}: unsupported schema {schema!r}; only public is supported")
    method = ident_value(match.group(5)) if match.group(5) else 'btree'
    table = tables.get(table_name)
    if table is None:
        raise ParseError(f"{path}:{line}: index {name!r} refers to unknown table {table_name!r}")
    try:
        key_text, pos = parenthesized(statement, match.end())
        after = statement[pos:]
        include_text = ''
        include_match = re.search(r'(?is)\bINCLUDE\s*', after)
        if include_match:
            include_text, _ = parenthesized(after, include_match.end())
        keys = split_top_level(key_text)
        includes = split_top_level(include_text) if include_text else []
        for key in keys:
            bare = re.fullmatch(rf'\s*({IDENT})\s*(?:(?:ASC|DESC)(?:\s+NULLS\s+(?:FIRST|LAST))?)?\s*', key, re.I)
            if bare:
                col = ident_value(bare.group(1))
                if col not in table.columns:
                    raise ValueError(f"index key {col!r} is not a column of {table_name}")
                table.columns[col].indexes.append(name)
                if unique and len(keys) == 1 and not re.search(r'(?is)\bWHERE\b', statement):
                    table.columns[col].uk = True
            else:
                # Expression keys still identify their referenced columns. Skip
                # string literals and retain the full original expression below.
                for token in re.finditer(r"'(?:''|[^'])*'|" + IDENT, key):
                    value = token.group()
                    if value.startswith("'"):
                        continue
                    col = ident_value(value)
                    if col in table.columns:
                        table.columns[col].indexes.append(name)
        for item in includes:
            bare = re.fullmatch(rf'\s*({IDENT})\s*', item)
            if bare:
                col = ident_value(bare.group(1))
                if col not in table.columns:
                    raise ValueError(f"INCLUDE column {col!r} is not a column of {table_name}")
                table.columns[col].includes.append(name)
        indexes.append(Index(name, table_name, method, key_text.strip(), include_text.strip(), unique, line, statement.strip()))
    except ValueError as exc:
        raise ParseError(f"{path}:{line}: unsupported CREATE INDEX {name!r}: {exc}") from exc


def parse_dump(path):
    try:
        text = path.read_text(encoding='utf-8')
    except OSError as exc:
        raise ParseError(f"{path}: {exc}") from exc
    tables, fks, indexes = {}, [], []
    for statement, line in source_statements(text):
        stripped = re.sub(r'(?s)^\s*(?:--[^\n]*\n\s*)*', '', statement)
        if re.match(r'(?is)^CREATE\s+TABLE\b', stripped):
            parse_create_table(stripped, path, line, tables)
        elif re.match(r'(?is)^CREATE\s+(?:UNIQUE\s+)?INDEX\b', stripped):
            parse_index(stripped, path, line, tables, indexes)
        elif re.match(r'(?is)^ALTER\s+TABLE\b.*\bADD\s+CONSTRAINT\b', stripped):
            parse_constraint(stripped, path, line, tables, fks, indexes)
    if not tables:
        raise ParseError(f"{path}: no supported CREATE TABLE statements found")
    for table in tables.values():
        for col in table.pk:
            if col not in table.columns:
                raise ParseError(f"{path}:{table.line}: PK refers to missing column {table.name}.{col}")
            table.columns[col].pk = True
            table.columns[col].not_null = True
        for _, cols in table.unique:
            if len(cols) == 1:
                if cols[0] not in table.columns:
                    raise ParseError(f"{path}:{table.line}: UNIQUE refers to missing column {table.name}.{cols[0]}")
                table.columns[cols[0]].uk = True
    for fk in fks:
        if fk.ref_table not in tables:
            raise ParseError(f"{path}:{fk.line}: FK {fk.name!r} refers to missing table {fk.ref_table!r}")
        if any(col not in tables[fk.ref_table].columns for col in fk.ref_columns):
            raise ParseError(f"{path}:{fk.line}: FK {fk.name!r} refers to missing target column")
    return tables, fks, indexes


def parse_selection(values, option, tables, path):
    requested = set()
    for group in values:
        for item in group.split(','):
            item = item.strip()
            if not item:
                raise ParseError(f"{path}: empty table name in {option}")
            # The accepted schema-qualified spelling is exactly public.<table>.
            if item.startswith('public.'):
                item = item[len('public.'):]
            if '.' in item:
                raise ParseError(f"{path}: invalid table name {item!r} in {option}; only table or public.table is supported")
            if item not in tables:
                raise ParseError(f"{path}: table {item!r} from {option} not found (exact names only)")
            requested.add(item)
    return requested


def mermaid_quote(text):
    return text.replace('\\', '\\\\').replace('"', '\\"').replace('\n', ' ')


def entity_id(name):
    if not re.fullmatch(r'[A-Za-z_][A-Za-z_0-9]*', name):
        return f'"{mermaid_quote(name)}"'
    return name


def foreign_key_is_unique(fk, tables, indexes):
    local_columns = set(fk.columns)
    table = tables[fk.table]
    if table.pk and set(table.pk) == local_columns:
        return True
    if any(set(columns) == local_columns for _, columns in table.unique):
        return True

    for index in indexes:
        if index.table != fk.table or not index.unique:
            continue
        if re.search(r'(?is)\bWHERE\b', index.statement):
            continue
        keys = split_top_level(index.keys)
        columns = []
        for key in keys:
            bare = re.fullmatch(
                rf'\s*({IDENT})\s*(?:(?:ASC|DESC)(?:\s+NULLS\s+(?:FIRST|LAST))?)?\s*',
                key,
                re.I,
            )
            if not bare:
                break
            columns.append(ident_value(bare.group(1)))
        else:
            if columns and set(columns) == local_columns:
                return True
    return False


def render(tables, fks, indexes, selected):
    lines = ["```mermaid", "erDiagram"]
    for name in sorted(selected):
        table = tables[name]
        lines.append(f"    {entity_id(name)} {{")
        for col in table.columns.values():
            keys = []
            if col.pk:
                keys.append('PK')
            if col.fk:
                keys.append('FK')
            if col.uk:
                keys.append('UK')
            key_suffix = f" {', '.join(keys)}" if keys else ''
            comments = (['IDX'] if col.indexes else [])
            if col.includes:
                comments.append(f"INCLUDE:{','.join(col.includes)}")
            comment = ','.join(comments)
            suffix = f' "{mermaid_quote(comment)}"' if comment else ''
            lines.append(f"        {col.type_name} {col.name}{key_suffix}{suffix}")
        lines.append("    }")
    for fk in fks:
        if fk.table in selected and fk.ref_table in selected:
            mandatory = all(tables[fk.table].columns[col].not_null for col in fk.columns)
            parent_side = '||' if mandatory else '|o'
            child_side = 'o|' if foreign_key_is_unique(fk, tables, indexes) else 'o{'
            lines.append(f"    {entity_id(fk.ref_table)} {parent_side}--{child_side} {entity_id(fk.table)} : \"{mermaid_quote(fk.name)}\"")
    lines.append("```")
    lines.extend(["", "### Indexes", ""])
    chosen_indexes = [idx for idx in indexes if idx.table in selected]
    if not chosen_indexes:
        lines.append("No indexes found for selected tables.")
    else:
        for idx in chosen_indexes:
            detail = f"{idx.method} ({idx.keys})"
            lines.append(f"- `{idx.table}`: `{idx.name}` ({'UNIQUE ' if idx.unique else ''}{detail})")
            if idx.statement:
                lines.extend(["  ```sql", f"  {idx.statement}", "  ```"])
            if idx.include:
                lines.append(f"  INCLUDE columns: `{idx.include}`")
    lines.append("")
    return '\n'.join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Convert a schema-only pg_dump SQL file to Mermaid ER Markdown. Table names match exactly; use table or public.table. Exclusions override inclusions.",
        epilog="Example: python3 docs/sql-to-mermaid.py docs/oppgave.sql --include oppgave,jobb --exclude public.jobb",
    )
    parser.add_argument('input', type=Path, help='schema-only pg_dump SQL file (read only)')
    parser.add_argument('--include', action='append', default=[], metavar='TABLE[,TABLE...]', help='include exact table names; repeatable')
    parser.add_argument('--exclude', action='append', default=[], metavar='TABLE[,TABLE...]', help='exclude exact table names; repeatable, takes precedence')
    parser.add_argument('--output', type=Path, help='write Markdown atomically instead of stdout')
    args = parser.parse_args(argv)
    try:
        tables, fks, indexes = parse_dump(args.input)
        includes = parse_selection(args.include, '--include', tables, args.input)
        excludes = parse_selection(args.exclude, '--exclude', tables, args.input)
        selected = (includes if args.include else set(tables)) - excludes
        if not selected:
            raise ParseError(f"{args.input}: no tables selected")
        if args.output:
            same_path = os.path.abspath(args.input) == os.path.abspath(args.output)
            if args.output.exists():
                same_path = same_path or os.path.samefile(args.input, args.output)
            if same_path:
                raise ParseError(f"refusing to overwrite input SQL file {args.input}")
        markdown = render(tables, fks, indexes, selected)
        if args.output:
            args.output.parent.mkdir(parents=False, exist_ok=True)
            fd, temp_name = tempfile.mkstemp(prefix=f'.{args.output.name}.', suffix='.tmp', dir=args.output.parent, text=True)
            try:
                with os.fdopen(fd, 'w', encoding='utf-8', newline='\n') as stream:
                    stream.write(markdown)
                os.chmod(temp_name, 0o644)
                os.replace(temp_name, args.output)
            except Exception:
                try:
                    os.unlink(temp_name)
                except OSError:
                    pass
                raise
        else:
            sys.stdout.write(markdown)
    except ParseError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2
    except OSError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
