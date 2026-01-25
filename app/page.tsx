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
    </div>
  );
}
