"use client";

import { useState } from "react";
import Link from "next/link";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import {
  getConcierges,
  createConcierge,
  updateConcierge,
  deleteConcierge,
} from "@/app/actions";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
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
import { toast } from "sonner";
import { concierges } from "@/db/schema";

type Concierge = typeof concierges.$inferSelect;

export default function ConciergesPage() {
  const queryClient = useQueryClient();
  const [open, setOpen] = useState(false);
  const [editingConcierge, setEditingConcierge] = useState<Concierge | null>(
    null,
  );
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);
  const [conciergeToDelete, setConciergeToDelete] = useState<string | null>(
    null,
  );

  const { data: conciergesList, isLoading } = useQuery({
    queryKey: ["concierges"],
    queryFn: getConcierges,
  });

  const createMutation = useMutation({
    mutationFn: createConcierge,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["concierges"] });
      toast.success("Concierge créé avec succès");
      setOpen(false);
      setEditingConcierge(null);
    },
    onError: () => {
      toast.error("Erreur lors de la création du concierge");
    },
  });

  const updateMutation = useMutation({
    mutationFn: ({
      code,
      data,
    }: {
      code: string;
      data: Partial<typeof concierges.$inferInsert>;
    }) => updateConcierge(code, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["concierges"] });
      toast.success("Concierge modifié avec succès");
      setOpen(false);
      setEditingConcierge(null);
    },
    onError: () => {
      toast.error("Erreur lors de la modification du concierge");
    },
  });

  const deleteMutation = useMutation({
    mutationFn: deleteConcierge,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["concierges"] });
      toast.success("Concierge supprimé avec succès");
      setDeleteDialogOpen(false);
      setConciergeToDelete(null);
    },
    onError: () => {
      toast.error("Erreur lors de la suppression du concierge");
    },
  });

  const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const formData = new FormData(e.currentTarget);
    const data = {
      code: formData.get("code") as string,
      nom: formData.get("nom") as string,
      prenom: formData.get("prenom") as string,
      telephone: formData.get("telephone") as string,
      email: formData.get("email") as string,
    };

    if (editingConcierge) {
      updateMutation.mutate({ code: editingConcierge.code, data });
    } else {
      createMutation.mutate(data);
    }
  };

  const handleEdit = (concierge: Concierge) => {
    setEditingConcierge(concierge);
    setOpen(true);
  };

  const handleDelete = (code: string) => {
    setConciergeToDelete(code);
    setDeleteDialogOpen(true);
  };

  const confirmDelete = () => {
    if (conciergeToDelete) {
      deleteMutation.mutate(conciergeToDelete);
    }
  };

  if (isLoading) {
    return <div className="container mx-auto p-6">Chargement...</div>;
  }

  return (
    <div className="container mx-auto p-6">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-3xl font-bold">Concierges</h1>
        <div className="flex gap-2">
          <Dialog
            open={open}
            onOpenChange={(value) => {
              setOpen(value);
              if (!value) setEditingConcierge(null);
            }}
          >
            <DialogTrigger asChild>
              <Button>Ajouter un concierge</Button>
            </DialogTrigger>
            <DialogContent className="sm:max-w-[500px]">
              <form onSubmit={handleSubmit}>
                <DialogHeader>
                  <DialogTitle>
                    {editingConcierge
                      ? "Modifier le concierge"
                      : "Nouveau concierge"}
                  </DialogTitle>
                  <DialogDescription>
                    Remplissez les informations du concierge
                  </DialogDescription>
                </DialogHeader>
                <div className="grid gap-4 py-4">
                  <div className="grid gap-2">
                    <Label htmlFor="code">Code *</Label>
                    <Input
                      id="code"
                      name="code"
                      defaultValue={editingConcierge?.code}
                      disabled={!!editingConcierge}
                      required
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="nom">Nom *</Label>
                    <Input
                      id="nom"
                      name="nom"
                      defaultValue={editingConcierge?.nom}
                      required
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="prenom">Prénom *</Label>
                    <Input
                      id="prenom"
                      name="prenom"
                      defaultValue={editingConcierge?.prenom}
                      required
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="telephone">Téléphone</Label>
                    <Input
                      id="telephone"
                      name="telephone"
                      defaultValue={editingConcierge?.telephone || ""}
                    />
                  </div>
                  <div className="grid gap-2">
                    <Label htmlFor="email">Email</Label>
                    <Input
                      id="email"
                      name="email"
                      type="email"
                      defaultValue={editingConcierge?.email || ""}
                    />
                  </div>
                </div>
                <DialogFooter>
                  <Button type="submit">
                    {editingConcierge ? "Modifier" : "Créer"}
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
          <TableCaption>Liste des concierges</TableCaption>
          <TableHeader>
            <TableRow>
              <TableHead>Code</TableHead>
              <TableHead>Nom</TableHead>
              <TableHead>Prénom</TableHead>
              <TableHead>Téléphone</TableHead>
              <TableHead>Email</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {conciergesList?.map((concierge) => (
              <TableRow key={concierge.code}>
                <TableCell className="font-medium">{concierge.code}</TableCell>
                <TableCell>{concierge.nom}</TableCell>
                <TableCell>{concierge.prenom}</TableCell>
                <TableCell>{concierge.telephone || "-"}</TableCell>
                <TableCell>{concierge.email || "-"}</TableCell>
                <TableCell className="text-right space-x-2">
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => handleEdit(concierge)}
                  >
                    Modifier
                  </Button>
                  <Button
                    variant="destructive"
                    size="sm"
                    onClick={() => handleDelete(concierge.code)}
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
              Cette action est irréversible. Le concierge sera définitivement
              supprimé.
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
