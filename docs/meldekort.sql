--
-- PostgreSQL database dump
--

\restrict Byigbkao2cCtjniBaIV4HVdsyPLjzttWjpGcJ4HIU6c1LfDJ5sTBuUiCLarSUd6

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: aktivitetsinformasjon; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aktivitetsinformasjon (
    id bigint NOT NULL,
    ident text NOT NULL,
    fagsak_system text NOT NULL,
    fagsak_nummer text NOT NULL,
    utfylling_referanse uuid NOT NULL,
    registreringstidspunkt timestamp without time zone NOT NULL,
    dato date NOT NULL,
    timer_arbeidet numeric(3,1),
    fravaer text
);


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
-- Name: jobb; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobb (
    id bigint NOT NULL,
    status character varying(50) DEFAULT 'KLAR'::character varying NOT NULL,
    type character varying(50) NOT NULL,
    neste_kjoring timestamp(3) without time zone NOT NULL,
    opprettet_tid timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    parameters text,
    payload text,
    sak_id bigint,
    behandling_id bigint,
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
-- Name: kelvin_fastsatt_periode; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_fastsatt_periode (
    id bigint NOT NULL,
    sak_id bigint,
    periode daterange NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL
);


--
-- Name: kelvin_fastsatt_periode_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_fastsatt_periode_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_fastsatt_periode_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_fastsatt_periode_id_seq OWNED BY public.kelvin_fastsatt_periode.id;


--
-- Name: kelvin_fritak_meldeplikt; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_fritak_meldeplikt (
    id bigint NOT NULL,
    sak_id bigint,
    periode daterange NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL
);


--
-- Name: kelvin_fritak_meldeplikt_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_fritak_meldeplikt_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_fritak_meldeplikt_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_fritak_meldeplikt_id_seq OWNED BY public.kelvin_fritak_meldeplikt.id;


--
-- Name: kelvin_meldeperiode; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_meldeperiode (
    id bigint NOT NULL,
    sak_id bigint NOT NULL,
    periode daterange NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL
);


--
-- Name: kelvin_meldeperiode_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_meldeperiode_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_meldeperiode_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_meldeperiode_id_seq OWNED BY public.kelvin_meldeperiode.id;


--
-- Name: kelvin_opplysningsbehov; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_opplysningsbehov (
    id bigint NOT NULL,
    sak_id bigint,
    periode daterange NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL
);


--
-- Name: kelvin_opplysningsbehov_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_opplysningsbehov_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_opplysningsbehov_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_opplysningsbehov_id_seq OWNED BY public.kelvin_opplysningsbehov.id;


--
-- Name: kelvin_person; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_person (
    id bigint NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sak_id bigint NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL
);


--
-- Name: kelvin_person_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_person_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_person_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_person_id_seq OWNED BY public.kelvin_person.id;


--
-- Name: kelvin_person_ident; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_person_ident (
    id bigint NOT NULL,
    person_id bigint NOT NULL,
    ident text NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP(3) NOT NULL,
    aktiv boolean
);


--
-- Name: kelvin_person_ident_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_person_ident_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_person_ident_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_person_ident_id_seq OWNED BY public.kelvin_person_ident.id;


--
-- Name: kelvin_person_sak_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_person_sak_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_person_sak_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_person_sak_id_seq OWNED BY public.kelvin_person.sak_id;


--
-- Name: kelvin_sak; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kelvin_sak (
    id bigint NOT NULL,
    saksnummer text NOT NULL,
    opprettet timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    oppdatert timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    saken_gjelder_for daterange,
    status text
);


--
-- Name: kelvin_sak_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kelvin_sak_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kelvin_sak_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kelvin_sak_id_seq OWNED BY public.kelvin_sak.id;


--
-- Name: timer_arbeidet_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.timer_arbeidet_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: timer_arbeidet_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.timer_arbeidet_id_seq OWNED BY public.aktivitetsinformasjon.id;


--
-- Name: utfylling; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.utfylling (
    id bigint NOT NULL,
    ident text NOT NULL,
    referanse uuid NOT NULL,
    periode daterange NOT NULL,
    opprettet timestamp(3) without time zone NOT NULL,
    sist_endret timestamp(3) without time zone NOT NULL,
    avsluttet boolean NOT NULL,
    flyt text NOT NULL,
    aktivt_steg text NOT NULL,
    svar jsonb NOT NULL,
    fagsaknummer text NOT NULL,
    fagsystem text NOT NULL,
    er_digitalisert boolean
);


--
-- Name: utfylling_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.utfylling_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: utfylling_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.utfylling_id_seq OWNED BY public.utfylling.id;


--
-- Name: varsel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.varsel (
    id bigint NOT NULL,
    varsel_id uuid NOT NULL,
    type_varsel text NOT NULL,
    type_varsel_om text NOT NULL,
    saksnummer text NOT NULL,
    sendingstidspunkt timestamp(3) without time zone NOT NULL,
    status text NOT NULL,
    for_periode daterange NOT NULL,
    opprettet timestamp(3) without time zone NOT NULL,
    sist_endret timestamp(3) without time zone NOT NULL
);


--
-- Name: varsel_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.varsel_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: varsel_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.varsel_id_seq OWNED BY public.varsel.id;


--
-- Name: aktivitetsinformasjon id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aktivitetsinformasjon ALTER COLUMN id SET DEFAULT nextval('public.timer_arbeidet_id_seq'::regclass);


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
-- Name: kelvin_fastsatt_periode id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_fastsatt_periode ALTER COLUMN id SET DEFAULT nextval('public.kelvin_fastsatt_periode_id_seq'::regclass);


--
-- Name: kelvin_fritak_meldeplikt id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_fritak_meldeplikt ALTER COLUMN id SET DEFAULT nextval('public.kelvin_fritak_meldeplikt_id_seq'::regclass);


--
-- Name: kelvin_meldeperiode id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_meldeperiode ALTER COLUMN id SET DEFAULT nextval('public.kelvin_meldeperiode_id_seq'::regclass);


--
-- Name: kelvin_opplysningsbehov id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_opplysningsbehov ALTER COLUMN id SET DEFAULT nextval('public.kelvin_opplysningsbehov_id_seq'::regclass);


--
-- Name: kelvin_person id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person ALTER COLUMN id SET DEFAULT nextval('public.kelvin_person_id_seq'::regclass);


--
-- Name: kelvin_person sak_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person ALTER COLUMN sak_id SET DEFAULT nextval('public.kelvin_person_sak_id_seq'::regclass);


--
-- Name: kelvin_person_ident id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person_ident ALTER COLUMN id SET DEFAULT nextval('public.kelvin_person_ident_id_seq'::regclass);


--
-- Name: kelvin_sak id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_sak ALTER COLUMN id SET DEFAULT nextval('public.kelvin_sak_id_seq'::regclass);


--
-- Name: utfylling id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utfylling ALTER COLUMN id SET DEFAULT nextval('public.utfylling_id_seq'::regclass);


--
-- Name: varsel id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varsel ALTER COLUMN id SET DEFAULT nextval('public.varsel_id_seq'::regclass);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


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
-- Name: kelvin_fastsatt_periode kelvin_fastsatt_periode_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_fastsatt_periode
    ADD CONSTRAINT kelvin_fastsatt_periode_pkey PRIMARY KEY (id);


--
-- Name: kelvin_fritak_meldeplikt kelvin_fritak_meldeplikt_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_fritak_meldeplikt
    ADD CONSTRAINT kelvin_fritak_meldeplikt_pkey PRIMARY KEY (id);


--
-- Name: kelvin_meldeperiode kelvin_meldeperiode_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_meldeperiode
    ADD CONSTRAINT kelvin_meldeperiode_pkey PRIMARY KEY (id);


--
-- Name: kelvin_opplysningsbehov kelvin_opplysningsbehov_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_opplysningsbehov
    ADD CONSTRAINT kelvin_opplysningsbehov_pkey PRIMARY KEY (id);


--
-- Name: kelvin_person_ident kelvin_person_ident_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person_ident
    ADD CONSTRAINT kelvin_person_ident_pkey PRIMARY KEY (id);


--
-- Name: kelvin_person kelvin_person_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person
    ADD CONSTRAINT kelvin_person_pkey PRIMARY KEY (id);


--
-- Name: kelvin_sak kelvin_sak_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_sak
    ADD CONSTRAINT kelvin_sak_pkey PRIMARY KEY (id);


--
-- Name: aktivitetsinformasjon timer_arbeidet_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aktivitetsinformasjon
    ADD CONSTRAINT timer_arbeidet_pkey PRIMARY KEY (id);


--
-- Name: utfylling utfylling_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.utfylling
    ADD CONSTRAINT utfylling_pkey PRIMARY KEY (id);


--
-- Name: varsel varsel_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varsel
    ADD CONSTRAINT varsel_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_aktivitetsinformasjon_fagsak_dato; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_aktivitetsinformasjon_fagsak_dato ON public.aktivitetsinformasjon USING btree (fagsak_system, fagsak_nummer, dato, registreringstidspunkt DESC);


--
-- Name: idx_jobb_behandling; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_behandling ON public.jobb USING btree (behandling_id);


--
-- Name: idx_jobb_historikk_jobb_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_historikk_jobb_id_status ON public.jobb_historikk USING btree (jobb_id, status);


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

CREATE INDEX idx_jobb_status ON public.jobb USING btree (status, sak_id, behandling_id, neste_kjoring);


--
-- Name: idx_jobb_status_neste_kjoring; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_status_neste_kjoring ON public.jobb USING btree (status, neste_kjoring);


--
-- Name: idx_jobb_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_jobb_type ON public.jobb USING btree (type);


--
-- Name: idx_kelvin_person_ident_ident; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_kelvin_person_ident_ident ON public.kelvin_person_ident USING btree (ident);


--
-- Name: idx_kelvin_sak_gjelder_for; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_kelvin_sak_gjelder_for ON public.kelvin_sak USING gist (saken_gjelder_for);


--
-- Name: idx_utfylling_avsluttet_sist_endret; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_utfylling_avsluttet_sist_endret ON public.utfylling USING btree (sist_endret DESC) WHERE (avsluttet = true);


--
-- Name: idx_varsel_saksnummer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_varsel_saksnummer ON public.varsel USING btree (saksnummer, type_varsel_om, status);


--
-- Name: idx_varsel_status_sist_endret; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_varsel_status_sist_endret ON public.varsel USING btree (status, sist_endret);


--
-- Name: idx_varsel_utsending; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_varsel_utsending ON public.varsel USING btree (sendingstidspunkt, status);


--
-- Name: timer_arbeidet_uthenting; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX timer_arbeidet_uthenting ON public.aktivitetsinformasjon USING btree (ident, fagsak_system, fagsak_nummer, dato);


--
-- Name: uidx_kelvin_fastsatt_periode; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_fastsatt_periode ON public.kelvin_fastsatt_periode USING btree (sak_id, periode);


--
-- Name: uidx_kelvin_fritak_meldeplikt; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_fritak_meldeplikt ON public.kelvin_fritak_meldeplikt USING btree (sak_id, periode);


--
-- Name: uidx_kelvin_meldeperiode; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_meldeperiode ON public.kelvin_meldeperiode USING btree (sak_id, periode);


--
-- Name: uidx_kelvin_opplysningsbehov; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_opplysningsbehov ON public.kelvin_opplysningsbehov USING btree (sak_id, periode);


--
-- Name: uidx_kelvin_person; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_person ON public.kelvin_person USING btree (sak_id);


--
-- Name: uidx_kelvin_person_ident; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_person_ident ON public.kelvin_person_ident USING btree (person_id, ident);


--
-- Name: uidx_kelvin_sak_saknummer; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_kelvin_sak_saknummer ON public.kelvin_sak USING btree (saksnummer);


--
-- Name: uidx_utfylling_avsluttet; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_utfylling_avsluttet ON public.utfylling USING btree (referanse) WHERE (avsluttet = true);


--
-- Name: uidx_varsel_planlagt_periode; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_varsel_planlagt_periode ON public.varsel USING btree (saksnummer, type_varsel_om, for_periode) WHERE (status = 'PLANLAGT'::text);


--
-- Name: uidx_varsel_referanse; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uidx_varsel_referanse ON public.varsel USING btree (varsel_id);


--
-- Name: utfylling_fagsaknummer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX utfylling_fagsaknummer ON public.utfylling USING btree (fagsaknummer);


--
-- Name: utfylling_ident_referanse_sist_endret; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX utfylling_ident_referanse_sist_endret ON public.utfylling USING btree (ident, referanse, sist_endret);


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
-- Name: kelvin_fastsatt_periode kelvin_fastsatt_periode_sak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_fastsatt_periode
    ADD CONSTRAINT kelvin_fastsatt_periode_sak_id_fkey FOREIGN KEY (sak_id) REFERENCES public.kelvin_sak(id);


--
-- Name: kelvin_fritak_meldeplikt kelvin_fritak_meldeplikt_sak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_fritak_meldeplikt
    ADD CONSTRAINT kelvin_fritak_meldeplikt_sak_id_fkey FOREIGN KEY (sak_id) REFERENCES public.kelvin_sak(id);


--
-- Name: kelvin_meldeperiode kelvin_meldeperiode_sak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_meldeperiode
    ADD CONSTRAINT kelvin_meldeperiode_sak_id_fkey FOREIGN KEY (sak_id) REFERENCES public.kelvin_sak(id);


--
-- Name: kelvin_opplysningsbehov kelvin_opplysningsbehov_sak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_opplysningsbehov
    ADD CONSTRAINT kelvin_opplysningsbehov_sak_id_fkey FOREIGN KEY (sak_id) REFERENCES public.kelvin_sak(id);


--
-- Name: kelvin_person_ident kelvin_person_ident_person_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person_ident
    ADD CONSTRAINT kelvin_person_ident_person_id_fkey FOREIGN KEY (person_id) REFERENCES public.kelvin_person(id);


--
-- Name: kelvin_person kelvin_person_sak_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kelvin_person
    ADD CONSTRAINT kelvin_person_sak_id_fkey FOREIGN KEY (sak_id) REFERENCES public.kelvin_sak(id);


--
-- Name: varsel varsel_saksnummer_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varsel
    ADD CONSTRAINT varsel_saksnummer_fkey FOREIGN KEY (saksnummer) REFERENCES public.kelvin_sak(saksnummer);


--
-- PostgreSQL database dump complete
--

\unrestrict Byigbkao2cCtjniBaIV4HVdsyPLjzttWjpGcJ4HIU6c1LfDJ5sTBuUiCLarSUd6

