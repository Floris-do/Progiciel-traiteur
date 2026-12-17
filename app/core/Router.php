<?php

// Lit l'URL /controleur/action/id et appelle le bon contrôleur.
// Exemple : /commande/detail/12  ->  CommandeController::detail(12)
class Router
{
    public function lancer(): void
    {
        try {
            $this->router();
        } catch (Throwable $e) {
            // Le détail de l'erreur reste dans le journal, pas à l'écran
            error_log($e);
            $this->erreur(500, 'Une erreur est survenue.');
        }
    }

    private function router(): void
    {
        $chemin = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?? '';
        $chemin = substr($chemin, strlen(BASE_URL));
        $segments = array_values(array_filter(explode('/', $chemin), 'strlen'));

        // Page d'accueil : le tableau des commandes
        if (count($segments) === 0) {
            $segments = ['commande', 'tableau'];
        }

        if (count($segments) < 2 || count($segments) > 3) {
            $this->erreur(404);
            return;
        }

        $controleur = strtolower($segments[0]);
        $action     = strtolower($segments[1]);
        $arguments  = [];

        // Seules des lettres sont acceptées, avant de s'en servir pour chercher une classe
        if (!preg_match('/^[a-z]+$/', $controleur) || !preg_match('/^[a-z]+$/', $action)) {
            $this->erreur(404);
            return;
        }

        if (isset($segments[2])) {
            if (!ctype_digit($segments[2])) {
                $this->erreur(404);
                return;
            }
            $arguments[] = (int) $segments[2];
        }

        $classe = ucfirst($controleur) . 'Controller';

        if (!class_exists($classe) || !is_subclass_of($classe, Controller::class)
            || !method_exists($classe, $action)) {
            $this->erreur(404);
            return;
        }

        // L'action doit être publique et écrite dans ce contrôleur (pas héritée de Controller)
        $methode = new ReflectionMethod($classe, $action);
        if (!$methode->isPublic() || $methode->isStatic()
            || $methode->getDeclaringClass()->getName() !== $classe
            || count($arguments) < $methode->getNumberOfRequiredParameters()
            || count($arguments) > $methode->getNumberOfParameters()) {
            $this->erreur(404);
            return;
        }

        $methode->invokeArgs(new $classe(), $arguments);
    }

    private function erreur(int $code, string $message = 'Page introuvable.'): void
    {
        http_response_code($code);
        require __DIR__ . '/../views/erreur.php';
    }
}
