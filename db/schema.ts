import {
  uuid,
  pgTable,
  varchar,
  integer,
  date,
  text,
  numeric,
  boolean,
  pgEnum,
  timestamp,
  real,
} from "drizzle-orm/pg-core";
import { relations } from "drizzle-orm";

// Enums
export const statutCommandeEnum = pgEnum("statut_commande", [
  "en_attente",
  "confirmee",
  "expediee",
  "livree",
  "annulee",
]);
export const statutArticleEnum = pgEnum("statut_article", [
  "disponible",
  "rupture",
  "archive",
]);
export const statutStockEnum = pgEnum("statut_stock", [
  "en_stock",
  "stock_bas",
  "rupture",
]);
export const modePaiementEnum = pgEnum("mode_paiement", [
  "especes",
  "carte",
  "virement",
  "cheque",
]);
export const typePaiementEnum = pgEnum("type_paiement", ["acompte", "complet"]);
export const typeContactEnum = pgEnum("type_contact", [
  "mobile",
  "fixe",
  "autre",
]);
export const statutAdherentEnum = pgEnum("statut_adherent", [
  "actif",
  "inactif",
  "expire",
]);

// Tables
export const concierges = pgTable("concierge", {
  code: varchar("code_concierge", { length: 255 }).primaryKey(),
  nom: varchar("nom_concierge", { length: 255 }).notNull(),
  prenom: varchar("prenom_concierge", { length: 255 }).notNull(),
  telephone: varchar("numero_telephone", { length: 50 }),
  email: varchar("email_concierge", { length: 255 }),
});

export const clients = pgTable("client", {
  code: varchar("code_client", { length: 255 }).primaryKey(),
  nom: varchar("nom_client", { length: 255 }).notNull(),
  prenom: varchar("prenom_client", { length: 255 }).notNull(),
  adressePostal: text("adresse_postal"),
  email: varchar("email", { length: 255 }),
  facebook: varchar("facebook", { length: 255 }),
  instagram: varchar("instagram", { length: 255 }),
  dateCreation: date("date_creation").defaultNow(),
});

export const contactsClient = pgTable("contact_client", {
  code: varchar("code_contact", { length: 255 }).primaryKey(),
  codeClient: varchar("code_client", { length: 255 })
    .notNull()
    .references(() => clients.code),
  nom: varchar("nom", { length: 255 }),
  prenom: varchar("prenom", { length: 255 }),
  telephone: varchar("numero_telephone", { length: 50 }).notNull(),
  typeContact: typeContactEnum("type_contact").default("mobile"),
});

export const adhesions = pgTable("adhesion", {
  code: varchar("code_adhesion", { length: 255 }).primaryKey(),
  codeClient: varchar("code_client", { length: 255 })
    .notNull()
    .references(() => clients.code),
  statut: statutAdherentEnum("statut_adherent").default("actif"),
  points: integer("points").default(0),
  pointsUtilises: integer("points_utilises").default(0),
  dateCreation: date("date_creation").defaultNow(),
  dateExpiration: date("date_expiration"),
});

export const commandes = pgTable("commande", {
  code: varchar("code_commande", { length: 255 }).primaryKey(),
  codeConcierge: varchar("code_concierge", { length: 255 }).references(
    () => concierges.code
  ),
  codeClient: varchar("code_client", { length: 255 }).references(
    () => clients.code
  ),
  statut: statutCommandeEnum("statut_commande").default("en_attente"),
  livraisonGratuite: boolean("livraison_gratuite").default(false),
  dateCreation: date("data_creation").defaultNow(),
  dateArrive: date("date_arrive"),
  note: text("note"),
});

export const paiements = pgTable("paiement", {
  code: varchar("code_paiement", { length: 255 }).primaryKey(),
  codeCommande: varchar("code_commande", { length: 255 })
    .notNull()
    .references(() => commandes.code),
  modePaiement: modePaiementEnum("mode_de_paiement").notNull(),
  montant: real("montant").notNull(),
  typePaiement: typePaiementEnum("type_paiement").default("complet"),
});

export const articles = pgTable("article", {
  code: varchar("code_article", { length: 255 }).primaryKey(),
  libelle: varchar("libelle", { length: 255 }).notNull(),
  prixAchat: real("prix_achat").notNull(),
  statut: statutArticleEnum("statut_article").default("disponible"),
});

export const stocks = pgTable("stock", {
  code: varchar("code_stock", { length: 255 }).primaryKey(),
  codeArticle: varchar("code_article", { length: 255 })
    .notNull()
    .references(() => articles.code),
  quantite: integer("quantite").default(0),
  statut: statutStockEnum("statut_stock").default("en_stock"),
  dateCreation: date("date_creation").defaultNow(),
  dateDerniereModif: date("date_derniere_modif"),
});

export const commandeArticles = pgTable("commande_article", {
  code: varchar("code_commande_article", { length: 255 }).primaryKey(),
  codeCommande: varchar("code_commande", { length: 255 })
    .notNull()
    .references(() => commandes.code),
  codeArticle: varchar("code_article", { length: 255 })
    .notNull()
    .references(() => articles.code),
  quantite: integer("quantite").notNull(),
  prixAchat: real("prix_achat").notNull(),
  prixVente: real("prix_vente").notNull(),
});

// Relations
export const conciergesRelations = relations(concierges, ({ many }) => ({
  commandes: many(commandes),
}));

export const clientsRelations = relations(clients, ({ many, one }) => ({
  commandes: many(commandes),
  contacts: many(contactsClient),
  adhesion: one(adhesions, {
    fields: [clients.code],
    references: [adhesions.codeClient],
  }),
}));

export const contactsClientRelations = relations(contactsClient, ({ one }) => ({
  client: one(clients, {
    fields: [contactsClient.codeClient],
    references: [clients.code],
  }),
}));

export const adhesionsRelations = relations(adhesions, ({ one }) => ({
  client: one(clients, {
    fields: [adhesions.codeClient],
    references: [clients.code],
  }),
}));

export const commandesRelations = relations(commandes, ({ one, many }) => ({
  concierge: one(concierges, {
    fields: [commandes.codeConcierge],
    references: [concierges.code],
  }),
  client: one(clients, {
    fields: [commandes.codeClient],
    references: [clients.code],
  }),
  paiements: many(paiements),
  articles: many(commandeArticles),
}));

export const paiementsRelations = relations(paiements, ({ one }) => ({
  commande: one(commandes, {
    fields: [paiements.codeCommande],
    references: [commandes.code],
  }),
}));

export const articlesRelations = relations(articles, ({ one, many }) => ({
  stock: one(stocks, {
    fields: [articles.code],
    references: [stocks.codeArticle],
  }),
  commandeArticles: many(commandeArticles),
}));

export const stocksRelations = relations(stocks, ({ one }) => ({
  article: one(articles, {
    fields: [stocks.codeArticle],
    references: [articles.code],
  }),
}));

export const commandeArticlesRelations = relations(
  commandeArticles,
  ({ one }) => ({
    commande: one(commandes, {
      fields: [commandeArticles.codeCommande],
      references: [commandes.code],
    }),
    article: one(articles, {
      fields: [commandeArticles.codeArticle],
      references: [articles.code],
    }),
  })
);
