import Link from "next/link";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Button } from "@/components/ui/button";

export default function Page() {
  const sections = [
    {
      title: "Concierges",
      description: "Gérer les concierges",
      href: "/concierges",
      icon: "👤",
    },
    {
      title: "Clients",
      description: "Gérer les clients et leurs contacts",
      href: "/clients",
      icon: "👥",
    },
    {
      title: "Commandes",
      description: "Gérer les commandes et paiements",
      href: "/commandes",
      icon: "📦",
    },
    {
      title: "Articles",
      description: "Gérer les articles et stocks",
      href: "/articles",
      icon: "🏷️",
    },
  ];

  return (
    <div className="container mx-auto p-6 max-w-6xl">
      <div className="mb-8">
        <h1 className="text-4xl font-bold mb-2">Gestion de Base de Données</h1>
        <p className="text-muted-foreground">
          Gérez vos concierges, clients, commandes et articles en toute
          simplicité
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {sections.map((section) => (
          <Card
            key={section.href}
            className="hover:shadow-lg transition-shadow"
          >
            <CardHeader>
              <CardTitle className="flex items-center gap-2 text-2xl">
                <span>{section.icon}</span>
                {section.title}
              </CardTitle>
              <CardDescription className="text-base">
                {section.description}
              </CardDescription>
            </CardHeader>
            <CardContent>
              <Link href={section.href}>
                <Button className="w-full">Accéder</Button>
              </Link>
            </CardContent>
          </Card>
        ))}
      </div>

      <div className="mt-12 p-6 bg-muted rounded-lg">
        <h2 className="text-2xl font-semibold mb-4">À propos</h2>
        <p className="text-muted-foreground mb-4">
          Cette application vous permet de gérer efficacement votre base de
          données avec les fonctionnalités suivantes :
        </p>
        <ul className="list-disc list-inside space-y-2 text-muted-foreground">
          <li>Gestion complète des concierges avec informations de contact</li>
          <li>Gestion des clients, contacts et adhésions</li>
          <li>Suivi des commandes avec statuts et paiements</li>
          <li>Gestion des articles et stocks en temps réel</li>
          <li>Interface intuitive avec notifications</li>
        </ul>
      </div>
    </div>
  );
}
