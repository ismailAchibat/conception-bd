--
-- PostgreSQL database dump
--

\restrict uHM1JbNSKGs663OfAfRkh4yBZREjxx7UyNBfpXWCy5dTWAhCpiOgM8FhEVHJtr1

-- Dumped from database version 17.7 (bdc8956)
-- Dumped by pg_dump version 17.7

-- Started on 2026-01-06 14:39:23

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 6 (class 2615 OID 24576)
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: neondb_owner
--

CREATE SCHEMA drizzle;


ALTER SCHEMA drizzle OWNER TO neondb_owner;

--
-- TOC entry 860 (class 1247 OID 24587)
-- Name: mode_paiement; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.mode_paiement AS ENUM (
    'chash',
    'virement'
);


ALTER TYPE public.mode_paiement OWNER TO neondb_owner;

--
-- TOC entry 863 (class 1247 OID 24596)
-- Name: statut_adherent; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_adherent AS ENUM (
    'silver',
    'gold',
    'platinum',
    'ultimate',
);


ALTER TYPE public.statut_adherent OWNER TO neondb_owner;

--
-- TOC entry 866 (class 1247 OID 24604)
-- Name: statut_article; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_article AS ENUM (
    'in stock',
    'available',
    'not available',
    'out of stock',
    'packed',
    'dispatched',
    'arrived',
    'delivered',
    'other'
);


ALTER TYPE public.statut_article OWNER TO neondb_owner;

--
-- TOC entry 869 (class 1247 OID 24612)
-- Name: statut_commande; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_commande AS ENUM (
    'to buy',
    'bought',
    'packed',
    'shipped',
    'arrived',
    'delivered',
    'done'
);


ALTER TYPE public.statut_commande OWNER TO neondb_owner;

--
-- TOC entry 872 (class 1247 OID 24624)
-- Name: statut_stock; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_stock AS ENUM (
    'en_stock',
    'stock_bas',
    'rupture'
);


ALTER TYPE public.statut_stock OWNER TO neondb_owner;


--
-- TOC entry 878 (class 1247 OID 24640)
-- Name: type_paiement; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.type_paiement AS ENUM (
    'acompte',
    'complet'
);


ALTER TYPE public.type_paiement OWNER TO neondb_owner;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 219 (class 1259 OID 24578)
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: neondb_owner
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


ALTER TABLE drizzle.__drizzle_migrations OWNER TO neondb_owner;

--
-- TOC entry 218 (class 1259 OID 24577)
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE; Schema: drizzle; Owner: neondb_owner
--

CREATE SEQUENCE drizzle.__drizzle_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNER TO neondb_owner;

--
-- TOC entry 3472 (class 0 OID 0)
-- Dependencies: 218
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: neondb_owner
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- TOC entry 220 (class 1259 OID 24645)
-- Name: adhesion; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.adhesion (
    code_adhesion character varying(255) NOT NULL,
    code_client character varying(255) NOT NULL,
    statut_adherent public.statut_adherent DEFAULT 'actif'::public.statut_adherent,
    points integer DEFAULT 0,
    points_utilises integer DEFAULT 0,
    date_creation date DEFAULT now(),
    date_expiration date
);


ALTER TABLE public.adhesion OWNER TO neondb_owner;

--
-- TOC entry 221 (class 1259 OID 24656)
-- Name: article; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.article (
    code_article character varying(255) NOT NULL,
    libelle character varying(255) NOT NULL,
    prix_achat real NOT NULL,
    statut_article public.statut_article DEFAULT 'disponible'::public.statut_article
);


ALTER TABLE public.article OWNER TO neondb_owner;

--
-- TOC entry 222 (class 1259 OID 24664)
-- Name: client; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.client (
    code_client character varying(255) NOT NULL,
    nom_client character varying(255) NOT NULL,
    prenom_client character varying(255) NOT NULL,
    adresse_postal text,
    email character varying(255),
    facebook character varying(255),
    instagram character varying(255),
    date_creation date DEFAULT now()
);


ALTER TABLE public.client OWNER TO neondb_owner;

--
-- TOC entry 224 (class 1259 OID 24679)
-- Name: commande; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.commande (
    code_commande character varying(255) NOT NULL,
    code_concierge character varying(255),
    code_client character varying(255),
    statut_commande public.statut_commande DEFAULT 'en_attente'::public.statut_commande,
    livraison_gratuite boolean DEFAULT false,
    data_creation date DEFAULT now(),
    date_arrive date,
    note text
);


ALTER TABLE public.commande OWNER TO neondb_owner;

--
-- TOC entry 223 (class 1259 OID 24672)
-- Name: commande_article; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.commande_article (
    code_commande_article character varying(255) NOT NULL,
    code_commande character varying(255) NOT NULL,
    code_article character varying(255) NOT NULL,
    quantite integer NOT NULL,
    prix_achat real NOT NULL,
    prix_vente real NOT NULL
);


ALTER TABLE public.commande_article OWNER TO neondb_owner;

--
-- TOC entry 225 (class 1259 OID 24689)
-- Name: concierge; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.concierge (
    code_concierge character varying(255) NOT NULL,
    nom_concierge character varying(255) NOT NULL,
    prenom_concierge character varying(255) NOT NULL,
    numero_telephone character varying(50),
    email_concierge character varying(255)
);


ALTER TABLE public.concierge OWNER TO neondb_owner;

--
-- TOC entry 226 (class 1259 OID 24696)
-- Name: contact_client; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.contact_client (
    code_contact character varying(255) NOT NULL,
    code_client character varying(255) NOT NULL,
    nom character varying(255),
    prenom character varying(255),
    numero_telephone character varying(50) NOT NULL
);


ALTER TABLE public.contact_client OWNER TO neondb_owner;

--
-- TOC entry 227 (class 1259 OID 24704)
-- Name: paiement; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.paiement (
    code_paiement character varying(255) NOT NULL,
    code_commande character varying(255) NOT NULL,
    mode_de_paiement public.mode_paiement NOT NULL,
    montant real NOT NULL,
    type_paiement public.type_paiement DEFAULT 'complet'::public.type_paiement
);


ALTER TABLE public.paiement OWNER TO neondb_owner;

--
-- TOC entry 228 (class 1259 OID 24712)
-- Name: stock; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.stock (
    code_stock character varying(255) NOT NULL,
    code_article character varying(255) NOT NULL,
    quantite integer DEFAULT 0,
    statut_stock public.statut_stock DEFAULT 'en_stock'::public.statut_stock,
    date_creation date DEFAULT now(),
    date_derniere_modif date
);


ALTER TABLE public.stock OWNER TO neondb_owner;

--
-- TOC entry 3268 (class 2604 OID 24581)
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: neondb_owner
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- TOC entry 3457 (class 0 OID 24578)
-- Dependencies: 219
-- Data for Name: __drizzle_migrations; Type: TABLE DATA; Schema: drizzle; Owner: neondb_owner
--

COPY drizzle.__drizzle_migrations (id, hash, created_at) FROM stdin;
1	91819a97e195bbbb273617ff6922d96c99912106c778b1d72e24100c5e8e591b	1767624911385
\.


--
-- TOC entry 3458 (class 0 OID 24645)
-- Dependencies: 220
-- Data for Name: adhesion; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.adhesion (code_adhesion, code_client, statut_adherent, points, points_utilises, date_creation, date_expiration) FROM stdin;
\.


--
-- TOC entry 3459 (class 0 OID 24656)
-- Dependencies: 221
-- Data for Name: article; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.article (code_article, libelle, prix_achat, statut_article) FROM stdin;
\.


--
-- TOC entry 3460 (class 0 OID 24664)
-- Dependencies: 222
-- Data for Name: client; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.client (code_client, nom_client, prenom_client, adresse_postal, email, facebook, instagram, date_creation) FROM stdin;
\.


--
-- TOC entry 3462 (class 0 OID 24679)
-- Dependencies: 224
-- Data for Name: commande; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.commande (code_commande, code_concierge, code_client, statut_commande, livraison_gratuite, data_creation, date_arrive, note) FROM stdin;
\.


--
-- TOC entry 3461 (class 0 OID 24672)
-- Dependencies: 223
-- Data for Name: commande_article; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.commande_article (code_commande_article, code_commande, code_article, quantite, prix_achat, prix_vente) FROM stdin;
\.


--
-- TOC entry 3463 (class 0 OID 24689)
-- Dependencies: 225
-- Data for Name: concierge; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.concierge (code_concierge, nom_concierge, prenom_concierge, numero_telephone, email_concierge) FROM stdin;
\.


--
-- TOC entry 3464 (class 0 OID 24696)
-- Dependencies: 226
-- Data for Name: contact_client; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.contact_client (code_contact, code_client, nom, prenom, numero_telephone, type_contact) FROM stdin;
\.


--
-- TOC entry 3465 (class 0 OID 24704)
-- Dependencies: 227
-- Data for Name: paiement; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.paiement (code_paiement, code_commande, mode_de_paiement, montant, type_paiement) FROM stdin;
\.


--
-- TOC entry 3466 (class 0 OID 24712)
-- Dependencies: 228
-- Data for Name: stock; Type: TABLE DATA; Schema: public; Owner: neondb_owner
--

COPY public.stock (code_stock, code_article, quantite, statut_stock, date_creation, date_derniere_modif) FROM stdin;
\.


--
-- TOC entry 3473 (class 0 OID 0)
-- Dependencies: 218
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: neondb_owner
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 1, true);


--
-- TOC entry 3284 (class 2606 OID 24585)
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: neondb_owner
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- TOC entry 3286 (class 2606 OID 24655)
-- Name: adhesion adhesion_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.adhesion
    ADD CONSTRAINT adhesion_pkey PRIMARY KEY (code_adhesion);


--
-- TOC entry 3288 (class 2606 OID 24663)
-- Name: article article_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.article
    ADD CONSTRAINT article_pkey PRIMARY KEY (code_article);


--
-- TOC entry 3290 (class 2606 OID 24671)
-- Name: client client_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_pkey PRIMARY KEY (code_client);


--
-- TOC entry 3292 (class 2606 OID 24678)
-- Name: commande_article commande_article_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_article
    ADD CONSTRAINT commande_article_pkey PRIMARY KEY (code_commande_article);


--
-- TOC entry 3294 (class 2606 OID 24688)
-- Name: commande commande_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande
    ADD CONSTRAINT commande_pkey PRIMARY KEY (code_commande);


--
-- TOC entry 3296 (class 2606 OID 24695)
-- Name: concierge concierge_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.concierge
    ADD CONSTRAINT concierge_pkey PRIMARY KEY (code_concierge);


--
-- TOC entry 3298 (class 2606 OID 24703)
-- Name: contact_client contact_client_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.contact_client
    ADD CONSTRAINT contact_client_pkey PRIMARY KEY (code_contact);


--
-- TOC entry 3300 (class 2606 OID 24711)
-- Name: paiement paiement_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.paiement
    ADD CONSTRAINT paiement_pkey PRIMARY KEY (code_paiement);


--
-- TOC entry 3302 (class 2606 OID 24721)
-- Name: stock stock_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.stock
    ADD CONSTRAINT stock_pkey PRIMARY KEY (code_stock);


--
-- TOC entry 3303 (class 2606 OID 24722)
-- Name: adhesion adhesion_code_client_client_code_client_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.adhesion
    ADD CONSTRAINT adhesion_code_client_client_code_client_fk FOREIGN KEY (code_client) REFERENCES public.client(code_client);


--
-- TOC entry 3304 (class 2606 OID 24732)
-- Name: commande_article commande_article_code_article_article_code_article_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_article
    ADD CONSTRAINT commande_article_code_article_article_code_article_fk FOREIGN KEY (code_article) REFERENCES public.article(code_article);


--
-- TOC entry 3305 (class 2606 OID 24727)
-- Name: commande_article commande_article_code_commande_commande_code_commande_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_article
    ADD CONSTRAINT commande_article_code_commande_commande_code_commande_fk FOREIGN KEY (code_commande) REFERENCES public.commande(code_commande);


--
-- TOC entry 3306 (class 2606 OID 24742)
-- Name: commande commande_code_client_client_code_client_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande
    ADD CONSTRAINT commande_code_client_client_code_client_fk FOREIGN KEY (code_client) REFERENCES public.client(code_client);


--
-- TOC entry 3307 (class 2606 OID 24737)
-- Name: commande commande_code_concierge_concierge_code_concierge_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande
    ADD CONSTRAINT commande_code_concierge_concierge_code_concierge_fk FOREIGN KEY (code_concierge) REFERENCES public.concierge(code_concierge);


--
-- TOC entry 3308 (class 2606 OID 24747)
-- Name: contact_client contact_client_code_client_client_code_client_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.contact_client
    ADD CONSTRAINT contact_client_code_client_client_code_client_fk FOREIGN KEY (code_client) REFERENCES public.client(code_client);


--
-- TOC entry 3309 (class 2606 OID 24752)
-- Name: paiement paiement_code_commande_commande_code_commande_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.paiement
    ADD CONSTRAINT paiement_code_commande_commande_code_commande_fk FOREIGN KEY (code_commande) REFERENCES public.commande(code_commande);


--
-- TOC entry 3310 (class 2606 OID 24757)
-- Name: stock stock_code_article_article_code_article_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.stock
    ADD CONSTRAINT stock_code_article_article_code_article_fk FOREIGN KEY (code_article) REFERENCES public.article(code_article);


--
-- TOC entry 2103 (class 826 OID 16394)
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: cloud_admin
--

ALTER DEFAULT PRIVILEGES FOR ROLE cloud_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO neon_superuser WITH GRANT OPTION;


--
-- TOC entry 2102 (class 826 OID 16393)
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: cloud_admin
--

ALTER DEFAULT PRIVILEGES FOR ROLE cloud_admin IN SCHEMA public GRANT ALL ON TABLES TO neon_superuser WITH GRANT OPTION;


-- Completed on 2026-01-06 14:39:26

--
-- PostgreSQL database dump complete
--

\unrestrict uHM1JbNSKGs663OfAfRkh4yBZREjxx7UyNBfpXWCy5dTWAhCpiOgM8FhEVHJtr1

