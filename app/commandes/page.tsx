"use client";

import { useState } from "react";
import Link from "next/link";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import {
  getCommandes,
  createCommande,
  updateCommande,
  deleteCommande,
  getConcierges,
  getClients,
} from "@/app/actions";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Textarea } from "@/components/ui/textarea";
import { Checkbox } from "@/components/ui/checkbox";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";
import {
  Table,
  TableBody,
  TableCaption,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { toast } from "sonner";
import { commandes } from "@/db/schema";

type Commande = typeof commandes.$inferSelect;

const STATUT_LABELS: Record<string, string> = {
  "to buy": "À acheter",
  bought: "Acheté",
  packed: "Emballé",
  shipped: "Expédié",
  arrived: "Arrivé",
  delivered: "Livré",
  done: "Terminé",
};

const STATUT_COLORS: Record<
  string,
  "default" | "secondary" | "destructive" | "outline"
> = {
  "to buy": "outline",
  bought: "secondary",
  packed: "default",
  shipped: "default",
  arrived: "secondary",
  delivered: "default",
  done: "default",
};

export default function CommandesPage() {
  const queryClient = useQueryClient();
  const [open, setOpen] = useState(false);
  const [editingCommande, setEditingCommande] = useState<Commande | null>(null);
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);
  const [commandeToDelete, setCommandeToDelete] = useState<string | null>(null);
  const [livraisonGratuite, setLivraisonGratuite] = useState(false);

  const { data: commandesList, isLoading } = useQuery({
    queryKey: ["commandes"],
    queryFn: getCommandes,
  });

  const { data: conciergesList } = useQuery({
    queryKey: ["concierges"],
    queryFn: getConcierges,
  });

  const { data: clientsList } = useQuery({
    queryKey: ["clients"],
    queryFn: getClients,
  });

  const createMutation = useMutation({
    mutationFn: createCommande,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["commandes"] });
      toast.success("Commande créée avec succès");
      setOpen(false);
      setEditingCommande(null);
      setLivraisonGratuite(false);
    },
    onError: () => {
      toast.error("Erreur lors de la création de la commande");
    },
  });

  const updateMutation = useMutation({
    mutationFn: ({
      code,
      data,
    }: {
      code: string;
      data: Partial<typeof commandes.$inferInsert>;
    }) => updateCommande(code, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["commandes"] });
      toast.success("Commande modifiée avec succès");
      setOpen(false);
      setEditingCommande(null);
      setLivraisonGratuite(false);
    },
    onError: () => {
      toast.error("Erreur lors de la modification de la commande");
    },
  });

  const deleteMutation = useMutation({
    mutationFn: deleteCommande,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["commandes"] });
      toast.success("Commande supprimée avec succès");
      setDeleteDialogOpen(false);
      setCommandeToDelete(null);
    },
    onError: () => {
      toast.error("Erreur lors de la suppression de la commande");
    },
  });

  const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const formData = new FormData(e.currentTarget);
    const data = {
      code: formData.get("code") as string,
      codeConcierge: (formData.get("codeConcierge") as string) || null,
      codeClient: (formData.get("codeClient") as string) || null,
      statut: (formData.get("statut") as any) || "to buy",
      livraisonGratuite,
      dateCreation: editingCommande?.dateCreation,
      dateArrive: (formData.get("dateArrive") as string) || null,
      note: (formData.get("note") as string) || null,
    };

    if (editingCommande) {
      updateMutation.mutate({ code: editingCommande.code, data });
    } else {
      createMutation.mutate(data);
    }
  };

  const handleEdit = (commande: Commande) => {
    setEditingCommande(commande);
    setLivraisonGratuite(commande.livraisonGratuite || false);
    setOpen(true);
  };

  const handleDelete = (code: string) => {
    setCommandeToDelete(code);
    setDeleteDialogOpen(true);
  };

  const confirmDelete = () => {
    if (commandeToDelete) {
      deleteMutation.mutate(commandeToDelete);
    }
  };

  if (isLoading) {
    return <div className="container mx-auto p-6">Chargement...</div>;
  }

  return (
    <div className="container mx-auto p-6">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-3xl font-bold">Commandes</h1>
        <div className="flex gap-2">
          <Dialog
            open={open}
            onOpenChange={(value) => {
              setOpen(value);
              if (!value) {
                setEditingCommande(null);
                setLivraisonGratuite(false);
              }
            }}
          >
            <DialogTrigger asChild>
              <Button>Ajouter une commande</Button>
            </DialogTrigger>
            <DialogContent className="sm:max-w-[600px] max-h-[90vh] overflow-y-auto">
              <form onSubmit={handleSubmit}>
                <DialogHeader>
                  <DialogTitle>
                    {editingCommande
                      ? "Modifier la commande"
                      : "Nouvelle commande"}
                  </DialogTitle>
                  <DialogDescription>
                    Remplissez les informations de la commande
                  </DialogDescription>
                </DialogHeader>
                <div className="grid gap-4 py-4">
                  <div className="grid gap-2">
                    <Label htmlFor="code">Code *</Label>
                    <Input
                      id="code"
                      name="code"
                      defaultValue={editingCommande?.code}
                      disabled={!!editingCommande}
                      required
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="codeClient">Client</Label>
                    <Select
                      name="codeClient"
                      defaultValue={editingCommande?.codeClient || undefined}
                    >
                      <SelectTrigger>
                        <SelectValue placeholder="Sélectionner un client" />
                      </SelectTrigger>
                      <SelectContent>
                        {clientsList?.map((client) => (
                          <SelectItem key={client.code} value={client.code}>
                            {client.nom} {client.prenom}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="codeConcierge">Concierge</Label>
                    <Select
                      name="codeConcierge"
                      defaultValue={editingCommande?.codeConcierge || undefined}
                    >
                      <SelectTrigger>
                        <SelectValue placeholder="Sélectionner un concierge" />
                      </SelectTrigger>
                      <SelectContent>
                        {conciergesList?.map((concierge) => (
                          <SelectItem
                            key={concierge.code}
                            value={concierge.code}
                          >
                            {concierge.nom} {concierge.prenom}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="statut">Statut</Label>
                    <Select
                      name="statut"
                      defaultValue={editingCommande?.statut || "to buy"}
                    >
                      <SelectTrigger>
                        <SelectValue />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="to buy">À acheter</SelectItem>
                        <SelectItem value="bought">Acheté</SelectItem>
                        <SelectItem value="packed">Emballé</SelectItem>
                        <SelectItem value="shipped">Expédié</SelectItem>
                        <SelectItem value="arrived">Arrivé</SelectItem>
                        <SelectItem value="delivered">Livré</SelectItem>
                        <SelectItem value="done">Terminé</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>
                  <div className="flex items-center space-x-2">
                    <Checkbox
                      id="livraisonGratuite"
                      checked={livraisonGratuite}
                      onCheckedChange={(checked) =>
                        setLivraisonGratuite(checked as boolean)
                      }
                    />
                    <Label
                      htmlFor="livraisonGratuite"
                      className="cursor-pointer"
                    >
                      Livraison gratuite
                    </Label>
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="dateArrive">Date d'arrivée</Label>
                    <Input
                      id="dateArrive"
                      name="dateArrive"
                      type="date"
                      defaultValue={editingCommande?.dateArrive || ""}
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="note">Note</Label>
                    <Textarea
                      id="note"
                      name="note"
                      defaultValue={editingCommande?.note || ""}
                    />
                  </div>
                </div>
                <DialogFooter>
                  <Button type="submit">
                    {editingCommande ? "Modifier" : "Créer"}
                  </Button>
                </DialogFooter>
              </form>
            </DialogContent>
          </Dialog>
          <Link href="/">
            <Button variant="outline">Retour à l'accueil</Button>
          </Link>
        </div>
      </div>

      <div className="border rounded-lg">
        <Table>
          <TableCaption>Liste des commandes</TableCaption>
          <TableHeader>
            <TableRow>
              <TableHead>Code</TableHead>
              <TableHead>Client</TableHead>
              <TableHead>Concierge</TableHead>
              <TableHead>Statut</TableHead>
              <TableHead>Livraison</TableHead>
              <TableHead>Date création</TableHead>
              <TableHead>Date arrivée</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {commandesList?.map((commande) => (
              <TableRow key={commande.code}>
                <TableCell className="font-medium">{commande.code}</TableCell>
                <TableCell>{commande.codeClient || "-"}</TableCell>
                <TableCell>{commande.codeConcierge || "-"}</TableCell>
                <TableCell>
                  <Badge variant={STATUT_COLORS[commande.statut || "to buy"]}>
                    {STATUT_LABELS[commande.statut || "to buy"]}
                  </Badge>
                </TableCell>
                <TableCell>
                  {commande.livraisonGratuite ? "✓ Gratuite" : "-"}
                </TableCell>
                <TableCell>{commande.dateCreation || "-"}</TableCell>
                <TableCell>{commande.dateArrive || "-"}</TableCell>
                <TableCell className="text-right space-x-2">
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => handleEdit(commande)}
                  >
                    Modifier
                  </Button>
                  <Button
                    variant="destructive"
                    size="sm"
                    onClick={() => handleDelete(commande.code)}
                  >
                    Supprimer
                  </Button>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>

      <AlertDialog open={deleteDialogOpen} onOpenChange={setDeleteDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Êtes-vous sûr ?</AlertDialogTitle>
            <AlertDialogDescription>
              Cette action est irréversible. La commande sera définitivement
              supprimée.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Annuler</AlertDialogCancel>
            <AlertDialogAction onClick={confirmDelete}>
              Supprimer
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
}
