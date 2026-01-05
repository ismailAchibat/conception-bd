CREATE TYPE "public"."mode_paiement" AS ENUM('especes', 'carte', 'virement', 'cheque');--> statement-breakpoint
CREATE TYPE "public"."statut_adherent" AS ENUM('actif', 'inactif', 'expire');--> statement-breakpoint
CREATE TYPE "public"."statut_article" AS ENUM('disponible', 'rupture', 'archive');--> statement-breakpoint
CREATE TYPE "public"."statut_commande" AS ENUM('en_attente', 'confirmee', 'expediee', 'livree', 'annulee');--> statement-breakpoint
CREATE TYPE "public"."statut_stock" AS ENUM('en_stock', 'stock_bas', 'rupture');--> statement-breakpoint
CREATE TYPE "public"."type_contact" AS ENUM('mobile', 'fixe', 'autre');--> statement-breakpoint
CREATE TYPE "public"."type_paiement" AS ENUM('acompte', 'complet');--> statement-breakpoint
CREATE TABLE "adhesion" (
	"code_adhesion" varchar(255) PRIMARY KEY NOT NULL,
	"code_client" varchar(255) NOT NULL,
	"statut_adherent" "statut_adherent" DEFAULT 'actif',
	"points" integer DEFAULT 0,
	"points_utilises" integer DEFAULT 0,
	"date_creation" date DEFAULT now(),
	"date_expiration" date
);
--> statement-breakpoint
CREATE TABLE "article" (
	"code_article" varchar(255) PRIMARY KEY NOT NULL,
	"libelle" varchar(255) NOT NULL,
	"prix_achat" real NOT NULL,
	"statut_article" "statut_article" DEFAULT 'disponible'
);
--> statement-breakpoint
CREATE TABLE "client" (
	"code_client" varchar(255) PRIMARY KEY NOT NULL,
	"nom_client" varchar(255) NOT NULL,
	"prenom_client" varchar(255) NOT NULL,
	"adresse_postal" text,
	"email" varchar(255),
	"facebook" varchar(255),
	"instagram" varchar(255),
	"date_creation" date DEFAULT now()
);
--> statement-breakpoint
CREATE TABLE "commande_article" (
	"code_commande_article" varchar(255) PRIMARY KEY NOT NULL,
	"code_commande" varchar(255) NOT NULL,
	"code_article" varchar(255) NOT NULL,
	"quantite" integer NOT NULL,
	"prix_achat" real NOT NULL,
	"prix_vente" real NOT NULL
);
--> statement-breakpoint
CREATE TABLE "commande" (
	"code_commande" varchar(255) PRIMARY KEY NOT NULL,
	"code_concierge" varchar(255),
	"code_client" varchar(255),
	"statut_commande" "statut_commande" DEFAULT 'en_attente',
	"livraison_gratuite" boolean DEFAULT false,
	"data_creation" date DEFAULT now(),
	"date_arrive" date,
	"note" text
);
--> statement-breakpoint
CREATE TABLE "concierge" (
	"code_concierge" varchar(255) PRIMARY KEY NOT NULL,
	"nom_concierge" varchar(255) NOT NULL,
	"prenom_concierge" varchar(255) NOT NULL,
	"numero_telephone" varchar(50),
	"email_concierge" varchar(255)
);
--> statement-breakpoint
CREATE TABLE "contact_client" (
	"code_contact" varchar(255) PRIMARY KEY NOT NULL,
	"code_client" varchar(255) NOT NULL,
	"nom" varchar(255),
	"prenom" varchar(255),
	"numero_telephone" varchar(50) NOT NULL,
	"type_contact" "type_contact" DEFAULT 'mobile'
);
--> statement-breakpoint
CREATE TABLE "paiement" (
	"code_paiement" varchar(255) PRIMARY KEY NOT NULL,
	"code_commande" varchar(255) NOT NULL,
	"mode_de_paiement" "mode_paiement" NOT NULL,
	"montant" real NOT NULL,
	"type_paiement" "type_paiement" DEFAULT 'complet'
);
--> statement-breakpoint
CREATE TABLE "stock" (
	"code_stock" varchar(255) PRIMARY KEY NOT NULL,
	"code_article" varchar(255) NOT NULL,
	"quantite" integer DEFAULT 0,
	"statut_stock" "statut_stock" DEFAULT 'en_stock',
	"date_creation" date DEFAULT now(),
	"date_derniere_modif" date
);
--> statement-breakpoint
ALTER TABLE "adhesion" ADD CONSTRAINT "adhesion_code_client_client_code_client_fk" FOREIGN KEY ("code_client") REFERENCES "public"."client"("code_client") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "commande_article" ADD CONSTRAINT "commande_article_code_commande_commande_code_commande_fk" FOREIGN KEY ("code_commande") REFERENCES "public"."commande"("code_commande") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "commande_article" ADD CONSTRAINT "commande_article_code_article_article_code_article_fk" FOREIGN KEY ("code_article") REFERENCES "public"."article"("code_article") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "commande" ADD CONSTRAINT "commande_code_concierge_concierge_code_concierge_fk" FOREIGN KEY ("code_concierge") REFERENCES "public"."concierge"("code_concierge") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "commande" ADD CONSTRAINT "commande_code_client_client_code_client_fk" FOREIGN KEY ("code_client") REFERENCES "public"."client"("code_client") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "contact_client" ADD CONSTRAINT "contact_client_code_client_client_code_client_fk" FOREIGN KEY ("code_client") REFERENCES "public"."client"("code_client") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "paiement" ADD CONSTRAINT "paiement_code_commande_commande_code_commande_fk" FOREIGN KEY ("code_commande") REFERENCES "public"."commande"("code_commande") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "stock" ADD CONSTRAINT "stock_code_article_article_code_article_fk" FOREIGN KEY ("code_article") REFERENCES "public"."article"("code_article") ON DELETE no action ON UPDATE no action;