--
-- PostgreSQL database dump
--

\restrict aYTKpYeNiPBOKkE9JEGYdH3RnmjEKlNx7fCCTrlfhehWYBtRWXIoOdbVmWHhsWr

-- Dumped from database version 16.16 (Debian 16.16-1.pgdg13+1)
-- Dumped by pg_dump version 16.16 (Debian 16.16-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: oppdater_oppgave_historikk(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.oppdater_oppgave_historikk() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO OPPGAVE_HISTORIKK (
        OPPGAVE_ID, STATUS,
        RESERVERT_AV,
        RESERVERT_TIDSPUNKT,
        ENHET,
        OPPFOLGINGSENHET,
        PAA_VENT_TIL,
        PAA_VENT_AARSAK,
        ENDRET_AV,
        ENDRET_TIDSPUNKT,
        VEILEDER_ARBEID,
        VEILEDER_SYKDOM,
        VENTE_BEGRUNNELSE
    )
    VALUES (
               NEW.id,
               NEW.STATUS,
               NEW.RESERVERT_AV,
               NEW.RESERVERT_TIDSPUNKT,
               NEW.ENHET,
               NEW.OPPFOLGINGSENHET,
               NEW.PAA_VENT_TIL,
               NEW.PAA_VENT_AARSAK,
               NEW.ENDRET_AV,
               NEW.ENDRET_TIDSPUNKT,
               NEW.VEILEDER_ARBEID,
               NEW.VEILEDER_SYKDOM,
               NEW.VENTE_BEGRUNNELSE
           );
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: filter; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.filter (
    id bigint NOT NULL,
    beskrivelse character varying(100) NOT NULL,
    slettet boolean DEFAULT false NOT NULL,
    opprettet_av character varying(20) NOT NULL,
    opprettet_tidspunkt timestamp(3) without time zone NOT NULL,
    endret_av character varying(20),
    endret_tidspunkt timestamp(3) without time zone,
    navn character varying(100) NOT NULL,
    type text DEFAULT 'GENERELL'::text NOT NULL,
    kun_med_gjenstaende_sykedager boolean DEFAULT false NOT NULL,
    behandling_opprettet_fom date,
    behandling_opprettet_tom date,
    kun_ny_sak_etter_opphor boolean DEFAULT false NOT NULL
);


--
-- Name: filter_avklaringsbehovtype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.filter_avklaringsbehovtype (
    id bigint NOT NULL,
    filter_id bigint NOT NULL,
    avklaringsbehovtype character varying(4) NOT NULL
);


--
-- Name: filter_avklaringsbehovtype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.filter_avklaringsbehovtype_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: filter_avklaringsbehovtype_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.filter_avklaringsbehovtype_id_seq OWNED BY public.filter_avklaringsbehovtype.id;


--
-- Name: filter_behandlingstype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.filter_behandlingstype (
    id bigint NOT NULL,
    filter_id bigint NOT NULL,
    behandlingstype character varying(40) NOT NULL
);


--
-- Name: filter_behandlingstype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.filter_behandlingstype_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: filter_behandlingstype_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.filter_behandlingstype_id_seq OWNED BY public.filter_behandlingstype.id;


--
-- Name: filter_enhet; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.filter_enhet (
    id bigint NOT NULL,
    filter_id bigint NOT NULL,
    enhet character varying(255) DEFAULT 'ALLE'::character varying NOT NULL,
    filter_modus character varying(10) DEFAULT 'INKLUDER'::character varying
);


--
-- Name: filter_enhet_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.filter_enhet_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: filter_enhet_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.filter_enhet_id_seq OWNED BY public.filter_enhet.id;


--
-- Name: filter_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.filter_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: filter_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.filter_id_seq OWNED BY public.filter.id;


--
-- Name: filter_markering; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.filter_markering (
    id bigint NOT NULL,
    filter_id bigint NOT NULL,
    type text NOT NULL,
    filtermodus text DEFAULT 'INKLUDER'::text NOT NULL
);


--
-- Name: filter_markering_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.filter_markering_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: filter_markering_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.filter_markering_id_seq OWNED BY public.filter_markering.id;


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: gjenstaende_sykedager; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gjenstaende_sykedager (
    behandling_ref uuid NOT NULL,
    grunnlag text NOT NULL,
    gjenstaende_dager integer,
    vurdert_til_og_med date,
    maksdato date,
    opprettet_tidspunkt timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    endret_tidspunkt timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: ikke_beslutter; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ikke_beslutter (
    behandling_ref uuid NOT NULL,
    identer text[] NOT NULL,
    opprettet_tidspunkt timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    endret_tidspunkt timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: jobb; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobb (
    id bigint NOT NULL,
    status character varying(50) DEFAULT 'KLAR'::character varying NOT NULL,
    type character varying(50) NOT NULL,
    sak_id bigint,
    behandling_id bigint,
    parameters text,
    payload text,
    neste_kjoring timestamp(3) without time zone NOT NULL,
    opprettet_tid timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    prioritet smallint DEFAULT 100 NOT NULL,
    kjorbar boolean DEFAULT false NOT NULL
);


--
-- Name: jobb_arkiv; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobb_arkiv (
    id bigint NOT NULL,
    status character varying(50) NOT NULL,
    type character varying(50) NOT NULL,
    sak_id bigint,
    behandling_id bigint,
    parameters text,
    payload text,
    neste_kjoring timestamp(3) without time zone NOT NULL,
    opprettet_tid timestamp(3) without time zone NOT NULL
);


--
-- Name: jobb_historikk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobb_historikk (
    id bigint NOT NULL,
    jobb_id bigint NOT NULL,
    status character varying(50) NOT NULL,
    feilmelding text,
    opprettet_tid timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: jobb_historikk_arkiv; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobb_historikk_arkiv (
    id bigint NOT NULL,
    jobb_id bigint NOT NULL,
    status character varying(50) NOT NULL,
    feilmelding text,
    opprettet_tid timestamp(3) without time zone NOT NULL
);


--
-- Name: jobb_historikk_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jobb_historikk_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobb_historikk_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jobb_historikk_id_seq OWNED BY public.jobb_historikk.id;


--
-- Name: jobb_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jobb_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobb_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jobb_id_seq OWNED BY public.jobb.id;


--
-- Name: jobb_kommentar; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobb_kommentar (
    id bigint NOT NULL,
    jobb_id bigint NOT NULL,
    skrevet_av text NOT NULL,
    tekst text NOT NULL,
    opprettet_tid timestamp(3) without time zone NOT NULL
);


--
-- Name: jobb_kommentar_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jobb_kommentar_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobb_kommentar_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jobb_kommentar_id_seq OWNED BY public.jobb_kommentar.id;


--
-- Name: markering; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.markering (
    id bigint NOT NULL,
    behandling_ref uuid NOT NULL,
    markering_type text NOT NULL,
    begrunnelse text,
    opprettet_av text DEFAULT 'Ukjent'::text NOT NULL,
    opprettet_tid timestamp with time zone DEFAULT now(),
    opprettet_av_navn text,
    hendelse_type text
);


--
-- Name: markering_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.markering_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: markering_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.markering_id_seq OWNED BY public.markering.id;


--
-- Name: mottatt_dokument; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mottatt_dokument (
    id bigint NOT NULL,
    type text NOT NULL,
    behandling_ref uuid NOT NULL,
    referanse text NOT NULL,
    opprettet_av character varying(20) NOT NULL,
    opprettet_tidspunkt timestamp(3) without time zone NOT NULL,
    registrert_lest_av character varying(20),
    registrert_lest_tidspunkt timestamp(3) without time zone,
    mottatt_tidspunkt timestamp(3) without time zone NOT NULL
);


--
-- Name: mottatt_dokument_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mottatt_dokument_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mottatt_dokument_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mottatt_dokument_id_seq OWNED BY public.mottatt_dokument.id;


--
-- Name: ny_sak_etter_opphor_arena; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ny_sak_etter_opphor_arena (
    behandling_ref uuid NOT NULL,
    er_kant_i_kant boolean NOT NULL,
    maksdato date NOT NULL,
    krav_fradato date,
    opprettet_tidspunkt timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    endret_tidspunkt timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: oppgave; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.oppgave (
    id bigint NOT NULL,
    saksnummer character varying(19),
    behandling_ref uuid,
    journalpost_id bigint,
    behandling_opprettet timestamp(3) without time zone NOT NULL,
    avklaringsbehov_type character varying(4) NOT NULL,
    status character varying(10) NOT NULL,
    reservert_av character varying(20),
    reservert_tidspunkt timestamp(3) without time zone,
    opprettet_av character varying(20) NOT NULL,
    opprettet_tidspunkt timestamp(3) without time zone NOT NULL,
    endret_av character varying(20),
    endret_tidspunkt timestamp(3) without time zone,
    behandlingstype character varying(40) NOT NULL,
    versjon bigint DEFAULT 0 NOT NULL,
    person_ident character varying(11),
    enhet character varying(20) NOT NULL,
    oppfolgingsenhet character varying(20),
    paa_vent_til date,
    paa_vent_aarsak character varying(80),
    veileder_arbeid character varying(20),
    aarsaker_til_behandling text[],
    vente_begrunnelse text,
    fortrolig_adresse boolean DEFAULT false NOT NULL,
    retur_aarsak text,
    retur_begrunnelse text,
    retur_aarsaker text[],
    retur_returnert_av text,
    veileder_sykdom character varying(20),
    uleste_dokumenter boolean DEFAULT false NOT NULL,
    aarsak_til_opprettelse text,
    reservert_av_navn text,
    er_skjermet boolean DEFAULT false NOT NULL,
    utloept_ventefrist date,
    siste_paa_vent_aarsak text,
    siste_vente_begrunnelse text,
    forrige_kvalitetssikrer_ident text,
    forrige_kvalitetssikrer_navn text,
    foresporsel_sendt_til_behandler boolean DEFAULT false NOT NULL,
    foresporsel_paaminnelse_dato timestamp(3) without time zone,
    foresporsel_paaminnelse_status text,
    foresporsel_paaminnelse_avbrutt boolean
);


--
-- Name: oppgave_historikk; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.oppgave_historikk (
    id bigint NOT NULL,
    oppgave_id bigint NOT NULL,
    status character varying(10) NOT NULL,
    reservert_av character varying(20),
    reservert_tidspunkt timestamp(3) without time zone,
    endret_av character varying(20),
    endret_tidspunkt timestamp(3) without time zone,
    enhet character varying(20),
    oppfolgingsenhet character varying(20),
    paa_vent_til date,
    paa_vent_aarsak character varying(80),
    veileder_arbeid character varying(20),
    veileder_sykdom character varying(20),
    vente_begrunnelse text
);


--
-- Name: oppgave_historikk_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.oppgave_historikk_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: oppgave_historikk_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.oppgave_historikk_id_seq OWNED BY public.oppgave_historikk.id;


--
-- Name: oppgave_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.oppgave_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: oppgave_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.oppgave_id_seq OWNED BY public.oppgave.id;


--
-- Name: tilbakekreving_oppgave_var; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tilbakekreving_oppgave_var (
    id bigint NOT NULL,
    oppgave_id bigint NOT NULL,
    tilbakekreving_url text NOT NULL,
    belop numeric(18,2) NOT NULL
);


--
-- Name: tilbakekreving_oppgave_var_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.tilbakekreving_oppgave_var_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: tilbakekreving_oppgave_var_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.tilbakekreving_oppgave_var_id_seq OWNED BY public.tilbakekreving_oppgave_var.id;


--
-- Name: ufore_vedtak; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ufore_vedtak (
    id bigint NOT NULL,
    behandling_ref uuid NOT NULL,
    virkningsdato date NOT NULL,
    status text NOT NULL,
    vedtak_fjernet_av character varying(20),
    vedtak_fjernet_tidspunkt timestamp(3) without time zone
);


--
-- Name: ufore_vedtak_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ufore_vedtak_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ufore_vedtak_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ufore_vedtak_id_seq OWNED BY public.ufore_vedtak.id;


--
-- Name: filter id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter ALTER COLUMN id SET DEFAULT nextval('public.filter_id_seq'::regclass);


--
-- Name: filter_avklaringsbehovtype id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_avklaringsbehovtype ALTER COLUMN id SET DEFAULT nextval('public.filter_avklaringsbehovtype_id_seq'::regclass);


--
-- Name: filter_behandlingstype id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_behandlingstype ALTER COLUMN id SET DEFAULT nextval('public.filter_behandlingstype_id_seq'::regclass);


--
-- Name: filter_enhet id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_enhet ALTER COLUMN id SET DEFAULT nextval('public.filter_enhet_id_seq'::regclass);


--
-- Name: filter_markering id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_markering ALTER COLUMN id SET DEFAULT nextval('public.filter_markering_id_seq'::regclass);


--
-- Name: jobb id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb ALTER COLUMN id SET DEFAULT nextval('public.jobb_id_seq'::regclass);


--
-- Name: jobb_historikk id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_historikk ALTER COLUMN id SET DEFAULT nextval('public.jobb_historikk_id_seq'::regclass);


--
-- Name: jobb_kommentar id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_kommentar ALTER COLUMN id SET DEFAULT nextval('public.jobb_kommentar_id_seq'::regclass);


--
-- Name: markering id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.markering ALTER COLUMN id SET DEFAULT nextval('public.markering_id_seq'::regclass);


--
-- Name: mottatt_dokument id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mottatt_dokument ALTER COLUMN id SET DEFAULT nextval('public.mottatt_dokument_id_seq'::regclass);


--
-- Name: oppgave id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oppgave ALTER COLUMN id SET DEFAULT nextval('public.oppgave_id_seq'::regclass);


--
-- Name: oppgave_historikk id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oppgave_historikk ALTER COLUMN id SET DEFAULT nextval('public.oppgave_historikk_id_seq'::regclass);


--
-- Name: tilbakekreving_oppgave_var id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tilbakekreving_oppgave_var ALTER COLUMN id SET DEFAULT nextval('public.tilbakekreving_oppgave_var_id_seq'::regclass);


--
-- Name: ufore_vedtak id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ufore_vedtak ALTER COLUMN id SET DEFAULT nextval('public.ufore_vedtak_id_seq'::regclass);


--
-- Name: filter_avklaringsbehovtype filter_avklaringsbehovtype_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_avklaringsbehovtype
    ADD CONSTRAINT filter_avklaringsbehovtype_pkey PRIMARY KEY (id);


--
-- Name: filter_behandlingstype filter_behandlingstype_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_behandlingstype
    ADD CONSTRAINT filter_behandlingstype_pkey PRIMARY KEY (id);


--
-- Name: filter_enhet filter_enhet_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_enhet
    ADD CONSTRAINT filter_enhet_pkey PRIMARY KEY (id);


--
-- Name: filter_markering filter_markering_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_markering
    ADD CONSTRAINT filter_markering_pkey PRIMARY KEY (id);


--
-- Name: filter filter_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter
    ADD CONSTRAINT filter_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: gjenstaende_sykedager gjenstaende_sykedager_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gjenstaende_sykedager
    ADD CONSTRAINT gjenstaende_sykedager_pkey PRIMARY KEY (behandling_ref);


--
-- Name: ikke_beslutter ikke_beslutter_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ikke_beslutter
    ADD CONSTRAINT ikke_beslutter_pkey PRIMARY KEY (behandling_ref);


--
-- Name: jobb_arkiv jobb_arkiv_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_arkiv
    ADD CONSTRAINT jobb_arkiv_pkey PRIMARY KEY (id);


--
-- Name: jobb_historikk_arkiv jobb_historikk_arkiv_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_historikk_arkiv
    ADD CONSTRAINT jobb_historikk_arkiv_pkey PRIMARY KEY (id);


--
-- Name: jobb_historikk jobb_historikk_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_historikk
    ADD CONSTRAINT jobb_historikk_pkey PRIMARY KEY (id);


--
-- Name: jobb_kommentar jobb_kommentar_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_kommentar
    ADD CONSTRAINT jobb_kommentar_pkey PRIMARY KEY (id);


--
-- Name: jobb jobb_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb
    ADD CONSTRAINT jobb_pkey PRIMARY KEY (id);


--
-- Name: markering markering_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.markering
    ADD CONSTRAINT markering_pkey PRIMARY KEY (id);


--
-- Name: mottatt_dokument mottatt_dokument_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mottatt_dokument
    ADD CONSTRAINT mottatt_dokument_pkey PRIMARY KEY (id);


--
-- Name: mottatt_dokument mottatt_dokument_referanse_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mottatt_dokument
    ADD CONSTRAINT mottatt_dokument_referanse_key UNIQUE (referanse);


--
-- Name: ny_sak_etter_opphor_arena ny_sak_etter_opphor_arena_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ny_sak_etter_opphor_arena
    ADD CONSTRAINT ny_sak_etter_opphor_arena_pkey PRIMARY KEY (behandling_ref);


--
-- Name: oppgave_historikk oppgave_historikk_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oppgave_historikk
    ADD CONSTRAINT oppgave_historikk_pkey PRIMARY KEY (id);


--
-- Name: oppgave oppgave_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oppgave
    ADD CONSTRAINT oppgave_pkey PRIMARY KEY (id);


--
-- Name: tilbakekreving_oppgave_var tilbakekreving_oppgave_var_oppgave_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tilbakekreving_oppgave_var
    ADD CONSTRAINT tilbakekreving_oppgave_var_oppgave_id_key UNIQUE (oppgave_id);


--
-- Name: tilbakekreving_oppgave_var tilbakekreving_oppgave_var_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tilbakekreving_oppgave_var
    ADD CONSTRAINT tilbakekreving_oppgave_var_pkey PRIMARY KEY (id);


--
-- Name: ufore_vedtak ufore_vedtak_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ufore_vedtak
    ADD CONSTRAINT ufore_vedtak_pkey PRIMARY KEY (id);


--
-- Name: ufore_vedtak uq_ufore_vedtak; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ufore_vedtak
    ADD CONSTRAINT uq_ufore_vedtak UNIQUE (behandling_ref, virkningsdato, status);


--
-- Name: filter_enheter_filter_id_enhet_uindex; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX filter_enheter_filter_id_enhet_uindex ON public.filter_enhet USING btree (filter_id, enhet);


--
-- Name: filter_markering_filter_id_type_uindex; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX filter_markering_filter_id_type_uindex ON public.filter_markering USING btree (filter_id, type);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_jobb_behandling; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_behandling ON public.jobb USING btree (behandling_id);


--
-- Name: idx_jobb_historikk_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_historikk_id_status ON public.jobb_historikk USING btree (jobb_id, status);


--
-- Name: idx_jobb_historikk_jobb_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_historikk_jobb_id ON public.jobb_historikk USING btree (jobb_id);


--
-- Name: idx_jobb_historikk_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_historikk_status ON public.jobb_historikk USING btree (status);


--
-- Name: idx_jobb_historikk_tid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_historikk_tid ON public.jobb_historikk USING btree (opprettet_tid);


--
-- Name: idx_jobb_kommentar_jobb_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_kommentar_jobb_id ON public.jobb_kommentar USING btree (jobb_id);


--
-- Name: idx_jobb_neste_kjoring; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_neste_kjoring ON public.jobb USING btree (neste_kjoring);


--
-- Name: idx_jobb_neste_kjoring_sak_behandling; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_neste_kjoring_sak_behandling ON public.jobb USING btree (sak_id, behandling_id, neste_kjoring);


--
-- Name: idx_jobb_plukkbar_prioritet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_plukkbar_prioritet ON public.jobb USING btree (prioritet, neste_kjoring) WHERE (((status)::text = 'KLAR'::text) AND kjorbar);


--
-- Name: idx_jobb_sak; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_sak ON public.jobb USING btree (sak_id);


--
-- Name: idx_jobb_sak_behandling; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_sak_behandling ON public.jobb USING btree (sak_id, behandling_id);


--
-- Name: idx_jobb_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_status ON public.jobb USING btree (status);


--
-- Name: idx_jobb_status_neste_kjoring; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_status_neste_kjoring ON public.jobb USING btree (status, neste_kjoring);


--
-- Name: idx_jobb_status_sak_behandling; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_status_sak_behandling ON public.jobb USING btree (status, sak_id, behandling_id, neste_kjoring);


--
-- Name: idx_jobb_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_type ON public.jobb USING btree (type);


--
-- Name: idx_markering_behandling_ref; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_markering_behandling_ref ON public.markering USING btree (behandling_ref);


--
-- Name: idx_mottatt_dokument_ulest_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_mottatt_dokument_ulest_type ON public.mottatt_dokument USING btree (behandling_ref, mottatt_tidspunkt DESC) INCLUDE (type) WHERE (registrert_lest_av IS NULL);


--
-- Name: idx_oppgave_aarsaker_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_aarsaker_gin ON public.oppgave USING gin (aarsaker_til_behandling) WHERE ((status)::text <> 'AVSLUTTET'::text);


--
-- Name: idx_oppgave_aktiv_avklaringsbehov_opprettet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_aktiv_avklaringsbehov_opprettet ON public.oppgave USING btree (avklaringsbehov_type, behandling_opprettet) WHERE ((status)::text <> 'AVSLUTTET'::text);


--
-- Name: idx_oppgave_aktiv_behandlingstype_avklaringsbehov; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_aktiv_behandlingstype_avklaringsbehov ON public.oppgave USING btree (behandlingstype, avklaringsbehov_type, behandling_opprettet) WHERE ((status)::text <> 'AVSLUTTET'::text);


--
-- Name: idx_oppgave_aktiv_reservert_av_opprettet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_aktiv_reservert_av_opprettet ON public.oppgave USING btree (reservert_av, behandling_opprettet) WHERE ((status)::text <> 'AVSLUTTET'::text);


--
-- Name: idx_oppgave_behandling_ref; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_behandling_ref ON public.oppgave USING btree (behandling_ref);


--
-- Name: idx_oppgave_enhet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_enhet ON public.oppgave USING btree (enhet);


--
-- Name: idx_oppgave_ledig_avklaringsbehov_opprettet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_ledig_avklaringsbehov_opprettet ON public.oppgave USING btree (avklaringsbehov_type, behandling_opprettet) WHERE (((status)::text <> 'AVSLUTTET'::text) AND (reservert_av IS NULL) AND (paa_vent_til IS NULL));


--
-- Name: idx_oppgave_oppfolgingsenhet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_oppfolgingsenhet ON public.oppgave USING btree (oppfolgingsenhet);


--
-- Name: idx_oppgave_person_ident; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_person_ident ON public.oppgave USING btree (person_ident);


--
-- Name: idx_oppgave_status_behandling_opprettet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_oppgave_status_behandling_opprettet ON public.oppgave USING btree (status, behandling_opprettet);


--
-- Name: oppgave_unique_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX oppgave_unique_index ON public.oppgave USING btree (COALESCE(saksnummer, ''::character varying), COALESCE((behandling_ref)::text, ''::text), COALESCE((journalpost_id)::text, ''::text), avklaringsbehov_type);


--
-- Name: oppgave oppgave_endring_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER oppgave_endring_trigger AFTER UPDATE ON public.oppgave FOR EACH ROW EXECUTE FUNCTION public.oppdater_oppgave_historikk();


--
-- Name: oppgave oppgave_opprettet_trigger; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER oppgave_opprettet_trigger AFTER INSERT ON public.oppgave FOR EACH ROW EXECUTE FUNCTION public.oppdater_oppgave_historikk();


--
-- Name: filter_avklaringsbehovtype filter_avklaringsbehovtype_filter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_avklaringsbehovtype
    ADD CONSTRAINT filter_avklaringsbehovtype_filter_id_fkey FOREIGN KEY (filter_id) REFERENCES public.filter(id);


--
-- Name: filter_behandlingstype filter_behandlingstype_filter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_behandlingstype
    ADD CONSTRAINT filter_behandlingstype_filter_id_fkey FOREIGN KEY (filter_id) REFERENCES public.filter(id);


--
-- Name: filter_enhet filter_enhet_filter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_enhet
    ADD CONSTRAINT filter_enhet_filter_id_fkey FOREIGN KEY (filter_id) REFERENCES public.filter(id);


--
-- Name: filter_markering filter_markering_filter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filter_markering
    ADD CONSTRAINT filter_markering_filter_id_fkey FOREIGN KEY (filter_id) REFERENCES public.filter(id);


--
-- Name: jobb_historikk jobb_historikk_jobb_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_historikk
    ADD CONSTRAINT jobb_historikk_jobb_id_fkey FOREIGN KEY (jobb_id) REFERENCES public.jobb(id);


--
-- Name: jobb_kommentar jobb_kommentar_jobb_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobb_kommentar
    ADD CONSTRAINT jobb_kommentar_jobb_id_fkey FOREIGN KEY (jobb_id) REFERENCES public.jobb(id);


--
-- Name: oppgave_historikk oppgave_historikk_oppgave_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oppgave_historikk
    ADD CONSTRAINT oppgave_historikk_oppgave_id_fkey FOREIGN KEY (oppgave_id) REFERENCES public.oppgave(id);


--
-- Name: tilbakekreving_oppgave_var tilbakekreving_oppgave_var_oppgave_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tilbakekreving_oppgave_var
    ADD CONSTRAINT tilbakekreving_oppgave_var_oppgave_id_fkey FOREIGN KEY (oppgave_id) REFERENCES public.oppgave(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict aYTKpYeNiPBOKkE9JEGYdH3RnmjEKlNx7fCCTrlfhehWYBtRWXIoOdbVmWHhsWr

