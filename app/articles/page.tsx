"use client";

import { useState } from "react";
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query";
import {
  getArticles,
  createArticle,
  updateArticle,
  deleteArticle,
} from "@/app/actions";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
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
import { articles } from "@/db/schema";

type Article = typeof articles.$inferSelect;

const STATUT_LABELS: Record<string, string> = {
  disponible: "Disponible",
  rupture: "Rupture",
  archive: "Archivé",
};

const STATUT_COLORS: Record<
  string,
  "default" | "secondary" | "destructive" | "outline"
> = {
  disponible: "default",
  rupture: "destructive",
  archive: "secondary",
};

export default function ArticlesPage() {
  const queryClient = useQueryClient();
  const [open, setOpen] = useState(false);
  const [editingArticle, setEditingArticle] = useState<Article | null>(null);
  const [deleteDialogOpen, setDeleteDialogOpen] = useState(false);
  const [articleToDelete, setArticleToDelete] = useState<string | null>(null);

  const { data: articlesList, isLoading } = useQuery({
    queryKey: ["articles"],
    queryFn: getArticles,
  });

  const createMutation = useMutation({
    mutationFn: createArticle,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["articles"] });
      toast.success("Article créé avec succès");
      setOpen(false);
      setEditingArticle(null);
    },
    onError: () => {
      toast.error("Erreur lors de la création de l'article");
    },
  });

  const updateMutation = useMutation({
    mutationFn: ({
      code,
      data,
    }: {
      code: string;
      data: Partial<typeof articles.$inferInsert>;
    }) => updateArticle(code, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["articles"] });
      toast.success("Article modifié avec succès");
      setOpen(false);
      setEditingArticle(null);
    },
    onError: () => {
      toast.error("Erreur lors de la modification de l'article");
    },
  });

  const deleteMutation = useMutation({
    mutationFn: deleteArticle,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["articles"] });
      toast.success("Article supprimé avec succès");
      setDeleteDialogOpen(false);
      setArticleToDelete(null);
    },
    onError: () => {
      toast.error("Erreur lors de la suppression de l'article");
    },
  });

  const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const formData = new FormData(e.currentTarget);
    const data = {
      code: formData.get("code") as string,
      libelle: formData.get("libelle") as string,
      prixAchat: parseFloat(formData.get("prixAchat") as string),
      statut: (formData.get("statut") as any) || "disponible",
    };

    if (editingArticle) {
      updateMutation.mutate({ code: editingArticle.code, data });
    } else {
      createMutation.mutate(data);
    }
  };

  const handleEdit = (article: Article) => {
    setEditingArticle(article);
    setOpen(true);
  };

  const handleDelete = (code: string) => {
    setArticleToDelete(code);
    setDeleteDialogOpen(true);
  };

  const confirmDelete = () => {
    if (articleToDelete) {
      deleteMutation.mutate(articleToDelete);
    }
  };

  if (isLoading) {
    return <div className="container mx-auto p-6">Chargement...</div>;
  }

  return (
    <div className="container mx-auto p-6">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-3xl font-bold">Articles</h1>
        <Dialog
          open={open}
          onOpenChange={(value) => {
            setOpen(value);
            if (!value) setEditingArticle(null);
          }}
        >
          <DialogTrigger asChild>
            <Button>Ajouter un article</Button>
          </DialogTrigger>
          <DialogContent className="sm:max-w-[500px]">
            <form onSubmit={handleSubmit}>
              <DialogHeader>
                <DialogTitle>
                  {editingArticle ? "Modifier l'article" : "Nouvel article"}
                </DialogTitle>
                <DialogDescription>
                  Remplissez les informations de l'article
                </DialogDescription>
              </DialogHeader>
              <div className="grid gap-4 py-4">
                <div className="grid gap-2">
                  <Label htmlFor="code">Code *</Label>
                  <Input
                    id="code"
                    name="code"
                    defaultValue={editingArticle?.code}
                    disabled={!!editingArticle}
                    required
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="libelle">Libellé *</Label>
                  <Input
                    id="libelle"
                    name="libelle"
                    defaultValue={editingArticle?.libelle}
                    required
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="prixAchat">Prix d'achat *</Label>
                  <Input
                    id="prixAchat"
                    name="prixAchat"
                    type="number"
                    step="0.01"
                    defaultValue={editingArticle?.prixAchat}
                    required
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="statut">Statut</Label>
                  <Select
                    name="statut"
                    defaultValue={editingArticle?.statut || "disponible"}
                  >
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="disponible">Disponible</SelectItem>
                      <SelectItem value="rupture">Rupture</SelectItem>
                      <SelectItem value="archive">Archivé</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
              </div>
              <DialogFooter>
                <Button type="submit">
                  {editingArticle ? "Modifier" : "Créer"}
                </Button>
              </DialogFooter>
            </form>
          </DialogContent>
        </Dialog>
      </div>

      <div className="border rounded-lg">
        <Table>
          <TableCaption>Liste des articles</TableCaption>
          <TableHeader>
            <TableRow>
              <TableHead>Code</TableHead>
              <TableHead>Libellé</TableHead>
              <TableHead>Prix d'achat</TableHead>
              <TableHead>Statut</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {articlesList?.map((article) => (
              <TableRow key={article.code}>
                <TableCell className="font-medium">{article.code}</TableCell>
                <TableCell>{article.libelle}</TableCell>
                <TableCell>{article.prixAchat.toFixed(2)} €</TableCell>
                <TableCell>
                  <Badge
                    variant={STATUT_COLORS[article.statut || "disponible"]}
                  >
                    {STATUT_LABELS[article.statut || "disponible"]}
                  </Badge>
                </TableCell>
                <TableCell className="text-right space-x-2">
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => handleEdit(article)}
                  >
                    Modifier
                  </Button>
                  <Button
                    variant="destructive"
                    size="sm"
                    onClick={() => handleDelete(article.code)}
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
              Cette action est irréversible. L'article sera définitivement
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
