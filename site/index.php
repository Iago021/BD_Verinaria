<?php

$abas = require __DIR__ . '/consultas.php';
$aba = $_GET['aba'] ?? 'cadastros';
if (!is_string($aba) || !isset($abas[$aba])) {
    $aba = 'cadastros';
}

$busca = $_GET['busca'] ?? '';
$busca = is_string($busca) ? trim($busca) : '';
[$tituloAba, $consultas] = $abas[$aba];
$tabelas = [];
$erro = false;

function escapar(string|int|null $valor): string
{
    return htmlspecialchars((string) ($valor ?? '—'), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

try {
    $host = getenv('VETDATA_HOST') ?: '127.0.0.1';
    $porta = getenv('VETDATA_PORT') ?: '3306';
    $usuario = getenv('VETDATA_USER') ?: 'root';
    $senha = getenv('VETDATA_PASSWORD');
    $pdo = new PDO(
        "mysql:host={$host};port={$porta};dbname=vetdata_minimo;charset=utf8mb4",
        $usuario,
        $senha === false ? '' : $senha,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_EMULATE_PREPARES => false],
    );
    foreach ($consultas as $titulo => [$colunas, $sql]) {
        $consulta = $pdo->prepare($sql);
        $parametros = $titulo === 'Animais'
            ? ['busca' => '%' . strtr($busca, ['!' => '!!', '%' => '!%', '_' => '!_']) . '%']
            : [];
        $consulta->execute($parametros);
        $tabelas[$titulo] = [$colunas, $consulta->fetchAll(PDO::FETCH_NUM)];
    }
} catch (PDOException $excecao) {
    http_response_code(503);
    error_log('VetData: ' . $excecao->getMessage());
    $erro = true;
}
?>
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><?= escapar($tituloAba) ?> · VetData</title>
  <link rel="stylesheet" href="estilo.css">
</head>
<body>
  <header class="site-header">
    <div class="container">
      <h1>VetData</h1>
      <p>Clínica veterinária Vida Animal</p>
      <nav aria-label="Seções do banco" class="abas">
        <?php foreach ($abas as $chave => [$rotulo]): ?>
          <a href="?aba=<?= escapar($chave) ?>"<?= $chave === $aba ? ' aria-current="page"' : '' ?>>
            <?= escapar($rotulo) ?>
          </a>
        <?php endforeach; ?>
      </nav>
    </div>
  </header>
  <main class="container tabelas">
    <?php if ($erro): ?>
      <p class="painel" role="alert">Não foi possível carregar as tabelas. Confira se o MariaDB está rodando e se o banco VetData já foi criado.</p>
    <?php else: ?>
      <?php foreach ($tabelas as $titulo => [$colunas, $linhas]): ?>
        <section class="painel">
          <div class="cabecalho-tabela">
            <h2><?= escapar($titulo) ?></h2>
            <?php if ($titulo === 'Animais'): ?>
              <form method="get">
                <input type="hidden" name="aba" value="cadastros">
                <div class="campo-busca">
                  <label for="busca">Buscar animais</label>
                  <input id="busca" name="busca" type="text" inputmode="search" value="<?= escapar($busca) ?>">
                </div>
                <button type="submit">Buscar</button>
              </form>
            <?php endif; ?>
          </div>
          <?php if ($linhas === []): ?>
            <p>Nenhum registro encontrado.</p>
          <?php else: ?>
            <div class="area-tabela">
              <table aria-label="<?= escapar($titulo) ?>">
                <thead><tr>
                  <?php foreach ($colunas as $coluna): ?>
                    <th scope="col"><?= escapar($coluna) ?></th>
                  <?php endforeach; ?>
                </tr></thead>
                <tbody>
                  <?php foreach ($linhas as $linha): ?>
                    <tr>
                      <?php foreach ($linha as $valor): ?>
                        <td><?= escapar($valor) ?></td>
                      <?php endforeach; ?>
                    </tr>
                  <?php endforeach; ?>
                </tbody>
              </table>
            </div>
          <?php endif; ?>
        </section>
      <?php endforeach; ?>
    <?php endif; ?>
  </main>
</body>
</html>
