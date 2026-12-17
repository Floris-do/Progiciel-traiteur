<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Erreur</title>
</head>
<body>
    <h1>Erreur <?= (int) $code ?></h1>
    <p><?= htmlspecialchars($message) ?></p>
    <p><a href="<?= htmlspecialchars(BASE_URL) ?>/">Retour à l'accueil</a></p>
</body>
</html>
