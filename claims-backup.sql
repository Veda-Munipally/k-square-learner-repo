--
-- PostgreSQL database dump
--

\restrict WhMMJSJOJYRIujKkALtiTDTV0VLqFVrX0oQT3SKVID9mCr82TWoPvC2KcLvATge

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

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
-- Name: claims; Type: TABLE; Schema: public; Owner: claims
--

CREATE TABLE public.claims (
    id integer NOT NULL,
    policy_number text NOT NULL,
    customer_name text NOT NULL,
    claim_type text NOT NULL,
    amount numeric(12,2) NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    status text DEFAULT 'submitted'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT claims_amount_check CHECK ((amount > (0)::numeric))
);


ALTER TABLE public.claims OWNER TO claims;

--
-- Name: claims_id_seq; Type: SEQUENCE; Schema: public; Owner: claims
--

CREATE SEQUENCE public.claims_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.claims_id_seq OWNER TO claims;

--
-- Name: claims_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: claims
--

ALTER SEQUENCE public.claims_id_seq OWNED BY public.claims.id;


--
-- Name: claims id; Type: DEFAULT; Schema: public; Owner: claims
--

ALTER TABLE ONLY public.claims ALTER COLUMN id SET DEFAULT nextval('public.claims_id_seq'::regclass);


--
-- Data for Name: claims; Type: TABLE DATA; Schema: public; Owner: claims
--

COPY public.claims (id, policy_number, customer_name, claim_type, amount, description, status, created_at) FROM stdin;
1	MM-POL-10234	Priya Nair	motor	45000.00	Kubernetes database connectivity test	submitted	2026-12-15 10:51:20.785046+00
\.


--
-- Name: claims_id_seq; Type: SEQUENCE SET; Schema: public; Owner: claims
--

SELECT pg_catalog.setval('public.claims_id_seq', 1, true);


--
-- Name: claims claims_pkey; Type: CONSTRAINT; Schema: public; Owner: claims
--

ALTER TABLE ONLY public.claims
    ADD CONSTRAINT claims_pkey PRIMARY KEY (id);


--
-- PostgreSQL database dump complete
--

\unrestrict WhMMJSJOJYRIujKkALtiTDTV0VLqFVrX0oQT3SKVID9mCr82TWoPvC2KcLvATge

