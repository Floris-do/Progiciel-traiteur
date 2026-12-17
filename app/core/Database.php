<?php

// Fournit la connexion PDO à la base, créée une seule fois.
class Database
{
    private static ?PDO $connexion = null;

    public static function getConnexion(): PDO
    {
        if (self::$connexion === null) {
            $config = require __DIR__ . '/../../config/config.php';

            $dsn = 'mysql:host=' . $config['host'] . ';dbname=' . $config['dbname'] . ';charset=utf8mb4';

            self::$connexion = new PDO($dsn, $config['user'], $config['password'], [
                // Une erreur SQL déclenche une exception
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                // Les résultats sont des tableaux associatifs : $plat['nom']
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                // Vraies requêtes préparées, faites par MySQL
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]);
        }

        return self::$connexion;
    }
}
