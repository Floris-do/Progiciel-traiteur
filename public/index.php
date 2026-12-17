<?php

// Point d'entrée : toutes les URL passent par ce fichier.

session_start();

// Dossier du site dans l'URL, ex. "/progiciel-traiteur/public" sous XAMPP, "" avec php -S
define('BASE_URL', rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/'));

// Charge automatiquement la classe demandée (nom du fichier = nom de la classe)
spl_autoload_register(function (string $classe): void {
    foreach (['core', 'controllers', 'models'] as $dossier) {
        $fichier = __DIR__ . '/../app/' . $dossier . '/' . $classe . '.php';
        if (is_file($fichier)) {
            require $fichier;
            return;
        }
    }
});

(new Router())->lancer();
