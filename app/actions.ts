"use server";

import { db } from "@/db";
import {
  concierges,
  clients,
  contactsClient,
  adhesions,
  commandes,
  paiements,
  articles,
  stocks,
  commandeArticles,
} from "@/db/schema";
import { eq } from "drizzle-orm";
import { revalidatePath } from "next/cache";

// Concierges
export async function getConcierges() {
  return await db.select().from(concierges);
}

export async function createConcierge(data: typeof concierges.$inferInsert) {
  await db.insert(concierges).values(data);
  revalidatePath("/concierges");
}

export async function updateConcierge(
  code: string,
  data: Partial<typeof concierges.$inferInsert>,
) {
  await db.update(concierges).set(data).where(eq(concierges.code, code));
  revalidatePath("/concierges");
}

export async function deleteConcierge(code: string) {
  await db.delete(concierges).where(eq(concierges.code, code));
  revalidatePath("/concierges");
}

// Clients
export async function getClients() {
  return await db.select().from(clients);
}

export async function createClient(data: typeof clients.$inferInsert) {
  await db.insert(clients).values(data);
  revalidatePath("/clients");
}

export async function updateClient(
  code: string,
  data: Partial<typeof clients.$inferInsert>,
) {
  await db.update(clients).set(data).where(eq(clients.code, code));
  revalidatePath("/clients");
}

export async function deleteClient(code: string) {
  await db.delete(clients).where(eq(clients.code, code));
  revalidatePath("/clients");
}

// Contacts Client
export async function getContactsClient(codeClient?: string) {
  if (codeClient) {
    return await db
      .select()
      .from(contactsClient)
      .where(eq(contactsClient.codeClient, codeClient));
  }
  return await db.select().from(contactsClient);
}

export async function createContactClient(
  data: typeof contactsClient.$inferInsert,
) {
  await db.insert(contactsClient).values(data);
  revalidatePath("/clients");
}

export async function deleteContactClient(code: string) {
  await db.delete(contactsClient).where(eq(contactsClient.code, code));
  revalidatePath("/clients");
}

// Adhésions
export async function getAdhesions() {
  return await db.select().from(adhesions);
}

export async function createAdhesion(data: typeof adhesions.$inferInsert) {
  await db.insert(adhesions).values(data);
  revalidatePath("/clients");
}

export async function updateAdhesion(
  code: string,
  data: Partial<typeof adhesions.$inferInsert>,
) {
  await db.update(adhesions).set(data).where(eq(adhesions.code, code));
  revalidatePath("/clients");
}

// Commandes
export async function getCommandes() {
  return await db.select().from(commandes);
}

export async function createCommande(data: typeof commandes.$inferInsert) {
  await db.insert(commandes).values(data);
  revalidatePath("/commandes");
}

export async function updateCommande(
  code: string,
  data: Partial<typeof commandes.$inferInsert>,
) {
  await db.update(commandes).set(data).where(eq(commandes.code, code));
  revalidatePath("/commandes");
}

export async function deleteCommande(code: string) {
  await db.delete(commandes).where(eq(commandes.code, code));
  revalidatePath("/commandes");
}

// Paiements
export async function getPaiements(codeCommande?: string) {
  if (codeCommande) {
    return await db
      .select()
      .from(paiements)
      .where(eq(paiements.codeCommande, codeCommande));
  }
  return await db.select().from(paiements);
}

export async function createPaiement(data: typeof paiements.$inferInsert) {
  await db.insert(paiements).values(data);
  revalidatePath("/commandes");
}

// Articles
export async function getArticles() {
  return await db
    .select({
      code: articles.code,
      libelle: articles.libelle,
      prixAchat: articles.prixAchat,
      statut: articles.statut,
      quantite: stocks.quantite,
    })
    .from(articles)
    .leftJoin(stocks, eq(articles.code, stocks.codeArticle));
}

export async function createArticle(data: typeof articles.$inferInsert) {
  await db.insert(articles).values(data);
  revalidatePath("/articles");
}

export async function updateArticle(
  code: string,
  data: Partial<typeof articles.$inferInsert>,
) {
  await db.update(articles).set(data).where(eq(articles.code, code));
  revalidatePath("/articles");
}

export async function deleteArticle(code: string) {
  await db.delete(articles).where(eq(articles.code, code));
  revalidatePath("/articles");
}

// Stocks
export async function getStocks() {
  return await db.select().from(stocks);
}

export async function createStock(data: typeof stocks.$inferInsert) {
  await db.insert(stocks).values(data);
  revalidatePath("/articles");
}

export async function updateStock(
  code: string,
  data: Partial<typeof stocks.$inferInsert>,
) {
  await db.update(stocks).set(data).where(eq(stocks.code, code));
  revalidatePath("/articles");
}

// Commande Articles
export async function getCommandeArticles(codeCommande?: string) {
  if (codeCommande) {
    return await db
      .select()
      .from(commandeArticles)
      .where(eq(commandeArticles.codeCommande, codeCommande));
  }
  return await db.select().from(commandeArticles);
}

export async function createCommandeArticle(
  data: typeof commandeArticles.$inferInsert,
) {
  await db.insert(commandeArticles).values(data);
  revalidatePath("/commandes");
}
