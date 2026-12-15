<?php
// Dane dostepowe do bazy pochodza ze zmiennych srodowiskowych (SetEnv w Apache),
// nie sa zapisane w kodzie.
$host = getenv('DB_HOST') ?: ($_SERVER['DB_HOST'] ?? 'localhost');
$name = getenv('DB_NAME') ?: ($_SERVER['DB_NAME'] ?? '');
$user = getenv('DB_USER') ?: ($_SERVER['DB_USER'] ?? '');
$pass = getenv('DB_PASS') ?: ($_SERVER['DB_PASS'] ?? '');

$db = new mysqli($host, $user, $pass, $name);
if ($db->connect_error) {
    http_response_code(500);
    die('Blad polaczenia z baza danych.');
}
$result = $db->query('SELECT model, przyklad, dostawca FROM uslugi ORDER BY model');
?>
<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="utf-8">
  <title>Laboratorium 1 - GCP</title>
  <style>
    body { font-family: sans-serif; margin: 2em; }
    table { border-collapse: collapse; }
    th, td { border: 1px solid #888; padding: 6px 12px; }
  </style>
</head>
<body>
  <h1>Modele uslug chmurowych</h1>
  <p>Dane odczytane z bazy MariaDB na maszynie wirtualnej Compute Engine.</p>
  <table>
    <tr><th>Model</th><th>Przyklad</th><th>Dostawca</th></tr>
    <?php while ($row = $result->fetch_assoc()): ?>
      <tr>
        <td><?= htmlspecialchars($row['model']) ?></td>
        <td><?= htmlspecialchars($row['przyklad']) ?></td>
        <td><?= htmlspecialchars($row['dostawca']) ?></td>
      </tr>
    <?php endwhile; ?>
  </table>
</body>
</html>
