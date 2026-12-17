<?php

// Classe parente des contrôleurs : méthodes communes.
abstract class Controller
{
    // Affiche une vue dans le gabarit commun (layout.php)
    protected function afficher(string $vue, array $donnees = [], bool $navigation = true): void
    {
        $fichier = __DIR__ . '/../views/' . $vue . '.php';
        if (!is_file($fichier)) {
            throw new RuntimeException('Vue introuvable : ' . $vue);
        }

        extract($donnees, EXTR_SKIP);

        ob_start();
        require $fichier;
        $contenu = ob_get_clean();

        require __DIR__ . '/../views/layout.php';
    }

    // Redirige vers une autre page du site, ex. rediriger('/commande/tableau')
    protected function rediriger(string $url): void
    {
        header('Location: ' . BASE_URL . $url);
        exit;
    }

    // Répond en JSON (pour le JavaScript)
    protected function json(array $donnees, int $code = 200): void
    {
        http_response_code($code);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($donnees);
        exit;
    }

    // Renvoie vers la connexion si personne n'est connecté
    protected function exigerConnexion(): void
    {
        if (empty($_SESSION['utilisateur_id'])) {
            $this->rediriger('/auth/connexion');
        }
    }
}
