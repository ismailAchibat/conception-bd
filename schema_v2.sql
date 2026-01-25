--
-- PostgreSQL database dump
--

\restrict ufosqy2ohGXe8Weih4fbh5P1CdOTuwclkvbboHSl866f8piiupIYLt3PpZ1K9hW

-- Dumped from database version 17.7 (e429a59)
-- Dumped by pg_dump version 17.7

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
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: neondb_owner
--

CREATE SCHEMA drizzle;


ALTER SCHEMA drizzle OWNER TO neondb_owner;

--
-- Name: mode_paiement; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.mode_paiement AS ENUM (
    'cash',
    'virement'
);


ALTER TYPE public.mode_paiement OWNER TO neondb_owner;

--
-- Name: statut_adherent; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_adherent AS ENUM (
    'silver',
    'gold',
    'platinum',
    'ultimate'
);


ALTER TYPE public.statut_adherent OWNER TO neondb_owner;

--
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
-- Name: statut_cadeau; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_cadeau AS ENUM (
    'disponible',
    'rupture',
    'indisponible'
);


ALTER TYPE public.statut_cadeau OWNER TO neondb_owner;

--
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
-- Name: statut_stock; Type: TYPE; Schema: public; Owner: neondb_owner
--

CREATE TYPE public.statut_stock AS ENUM (
    'en_stock',
    'stock_bas',
    'rupture'
);


ALTER TYPE public.statut_stock OWNER TO neondb_owner;

--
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
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: neondb_owner
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


ALTER TABLE drizzle.__drizzle_migrations OWNER TO neondb_owner;

--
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
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: neondb_owner
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- Name: adhesion; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.adhesion (
    code_adhesion character varying(255) NOT NULL,
    code_client character varying(255) NOT NULL,
    statut_adherent public.statut_adherent DEFAULT 'silver'::public.statut_adherent,
    points integer DEFAULT 0,
    points_utilises integer DEFAULT 0,
    date_creation date DEFAULT now(),
    date_expiration date
);


ALTER TABLE public.adhesion OWNER TO neondb_owner;

--
-- Name: article; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.article (
    code_article character varying(255) NOT NULL,
    libelle character varying(255) NOT NULL,
    prix_achat real NOT NULL,
    statut_article public.statut_article DEFAULT 'in stock'::public.statut_article
);


ALTER TABLE public.article OWNER TO neondb_owner;

--
-- Name: catalogue_cadeau; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.catalogue_cadeau (
    code_cadeau character varying(255) NOT NULL,
    libelle character varying(255) NOT NULL,
    prix integer NOT NULL,
    quantite integer DEFAULT 0,
    statut_cadeau public.statut_cadeau DEFAULT 'disponible'::public.statut_cadeau
);


ALTER TABLE public.catalogue_cadeau OWNER TO neondb_owner;

--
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
-- Name: commande; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.commande (
    code_commande character varying(255) NOT NULL,
    code_concierge character varying(255),
    code_client character varying(255),
    statut_commande public.statut_commande DEFAULT 'to buy'::public.statut_commande,
    livraison_gratuite boolean DEFAULT false,
    data_creation date DEFAULT now(),
    date_arrive date,
    note text
);


ALTER TABLE public.commande OWNER TO neondb_owner;

--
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
-- Name: commande_cadeau; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.commande_cadeau (
    code_commande_cadeau character varying(255) NOT NULL,
    code_commande character varying(255) NOT NULL,
    code_echange_points character varying(255) NOT NULL,
    quantite integer DEFAULT 1
);


ALTER TABLE public.commande_cadeau OWNER TO neondb_owner;

--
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
-- Name: echange_points; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.echange_points (
    code_echange_points character varying(255) NOT NULL,
    code_adhesion character varying(255) NOT NULL,
    code_cadeau character varying(255) NOT NULL,
    quantite integer DEFAULT 1,
    date_echange date DEFAULT now()
);


ALTER TABLE public.echange_points OWNER TO neondb_owner;

--
-- Name: paiement; Type: TABLE; Schema: public; Owner: neondb_owner
--

CREATE TABLE public.paiement (
    code_paiement character varying(255) NOT NULL,
    code_commande character varying(255) NOT NULL,
    mode_de_paiement public.mode_paiement,
    montant real NOT NULL,
    type_paiement public.type_paiement DEFAULT 'complet'::public.type_paiement
);


ALTER TABLE public.paiement OWNER TO neondb_owner;

--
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
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: neondb_owner
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: neondb_owner
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- Name: adhesion adhesion_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.adhesion
    ADD CONSTRAINT adhesion_pkey PRIMARY KEY (code_adhesion);


--
-- Name: article article_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.article
    ADD CONSTRAINT article_pkey PRIMARY KEY (code_article);


--
-- Name: catalogue_cadeau catalogue_cadeau_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.catalogue_cadeau
    ADD CONSTRAINT catalogue_cadeau_pkey PRIMARY KEY (code_cadeau);


--
-- Name: client client_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.client
    ADD CONSTRAINT client_pkey PRIMARY KEY (code_client);


--
-- Name: commande_article commande_article_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_article
    ADD CONSTRAINT commande_article_pkey PRIMARY KEY (code_commande_article);


--
-- Name: commande_cadeau commande_cadeau_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_cadeau
    ADD CONSTRAINT commande_cadeau_pkey PRIMARY KEY (code_commande_cadeau);


--
-- Name: commande commande_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande
    ADD CONSTRAINT commande_pkey PRIMARY KEY (code_commande);


--
-- Name: concierge concierge_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.concierge
    ADD CONSTRAINT concierge_pkey PRIMARY KEY (code_concierge);


--
-- Name: contact_client contact_client_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.contact_client
    ADD CONSTRAINT contact_client_pkey PRIMARY KEY (code_contact);


--
-- Name: echange_points echange_points_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.echange_points
    ADD CONSTRAINT echange_points_pkey PRIMARY KEY (code_echange_points);


--
-- Name: paiement paiement_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.paiement
    ADD CONSTRAINT paiement_pkey PRIMARY KEY (code_paiement);


--
-- Name: stock stock_pkey; Type: CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.stock
    ADD CONSTRAINT stock_pkey PRIMARY KEY (code_stock);


--
-- Name: adhesion adhesion_code_client_client_code_client_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.adhesion
    ADD CONSTRAINT adhesion_code_client_client_code_client_fk FOREIGN KEY (code_client) REFERENCES public.client(code_client);


--
-- Name: commande_article commande_article_code_article_article_code_article_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_article
    ADD CONSTRAINT commande_article_code_article_article_code_article_fk FOREIGN KEY (code_article) REFERENCES public.article(code_article);


--
-- Name: commande_article commande_article_code_commande_commande_code_commande_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_article
    ADD CONSTRAINT commande_article_code_commande_commande_code_commande_fk FOREIGN KEY (code_commande) REFERENCES public.commande(code_commande);


--
-- Name: commande_cadeau commande_cadeau_code_commande_commande_code_commande_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_cadeau
    ADD CONSTRAINT commande_cadeau_code_commande_commande_code_commande_fk FOREIGN KEY (code_commande) REFERENCES public.commande(code_commande);


--
-- Name: commande_cadeau commande_cadeau_code_echange_points_echange_points_code_echange; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande_cadeau
    ADD CONSTRAINT commande_cadeau_code_echange_points_echange_points_code_echange FOREIGN KEY (code_echange_points) REFERENCES public.echange_points(code_echange_points);


--
-- Name: commande commande_code_client_client_code_client_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande
    ADD CONSTRAINT commande_code_client_client_code_client_fk FOREIGN KEY (code_client) REFERENCES public.client(code_client);


--
-- Name: commande commande_code_concierge_concierge_code_concierge_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.commande
    ADD CONSTRAINT commande_code_concierge_concierge_code_concierge_fk FOREIGN KEY (code_concierge) REFERENCES public.concierge(code_concierge);


--
-- Name: contact_client contact_client_code_client_client_code_client_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.contact_client
    ADD CONSTRAINT contact_client_code_client_client_code_client_fk FOREIGN KEY (code_client) REFERENCES public.client(code_client);


--
-- Name: echange_points echange_points_code_adhesion_adhesion_code_adhesion_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.echange_points
    ADD CONSTRAINT echange_points_code_adhesion_adhesion_code_adhesion_fk FOREIGN KEY (code_adhesion) REFERENCES public.adhesion(code_adhesion);


--
-- Name: echange_points echange_points_code_cadeau_catalogue_cadeau_code_cadeau_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.echange_points
    ADD CONSTRAINT echange_points_code_cadeau_catalogue_cadeau_code_cadeau_fk FOREIGN KEY (code_cadeau) REFERENCES public.catalogue_cadeau(code_cadeau);


--
-- Name: paiement paiement_code_commande_commande_code_commande_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.paiement
    ADD CONSTRAINT paiement_code_commande_commande_code_commande_fk FOREIGN KEY (code_commande) REFERENCES public.commande(code_commande);


--
-- Name: stock stock_code_article_article_code_article_fk; Type: FK CONSTRAINT; Schema: public; Owner: neondb_owner
--

ALTER TABLE ONLY public.stock
    ADD CONSTRAINT stock_code_article_article_code_article_fk FOREIGN KEY (code_article) REFERENCES public.article(code_article);


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: cloud_admin
--

ALTER DEFAULT PRIVILEGES FOR ROLE cloud_admin IN SCHEMA public GRANT ALL ON SEQUENCES TO neon_superuser WITH GRANT OPTION;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: cloud_admin
--

ALTER DEFAULT PRIVILEGES FOR ROLE cloud_admin IN SCHEMA public GRANT ALL ON TABLES TO neon_superuser WITH GRANT OPTION;


--
-- PostgreSQL database dump complete
--

\unrestrict ufosqy2ohGXe8Weih4fbh5P1CdOTuwclkvbboHSl866f8piiupIYLt3PpZ1K9hW

