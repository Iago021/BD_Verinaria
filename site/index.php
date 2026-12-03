<?php

$abas = require __DIR__ . '/consultas.php';
$abaPadrao = isset($_GET['busca']) ? 'cadastros' : 'agenda';
$aba = $_GET['aba'] ?? $abaPadrao;
if (!is_string($aba) || !isset($abas[$aba])) {
    $aba = $abaPadrao;
}

[$tituloAba, $consultas] = $abas[$aba];
$tabela = $_GET['tabela'] ?? '';
if (!is_string($tabela) || !isset($consultas[$tabela])) {
    $tabela = array_key_first($consultas);
}
[$titulo, $colunas, $sql] = $consultas[$tabela];

$buscavel = in_array($tabela, ['animais', 'atendimentos'], true);
$busca = $_GET['busca'] ?? '';
$busca = $buscavel && is_string($busca) ? trim($busca) : '';
$pagina = filter_input(INPUT_GET, 'pagina', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]) ?: 1;
$porPagina = 6;
$linhas = [];
$erro = false;

function escapar(string|int|null $valor): string
{
    return htmlspecialchars((string) ($valor ?? '—'), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function endereco(string $aba, string $tabela = '', string $busca = '', int $pagina = 1): string
{
    $parametros = ['aba' => $aba];
    if ($tabela !== '') {
        $parametros['tabela'] = $tabela;
    }
    if ($busca !== '') {
        $parametros['busca'] = $busca;
    }
    if ($pagina > 1) {
        $parametros['pagina'] = $pagina;
    }
    return '?' . http_build_query($parametros);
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
    $parametros = $buscavel
        ? ['busca' => '%' . strtr($busca, ['!' => '!!', '%' => '!%', '_' => '!_']) . '%']
        : [];

    $pdo->exec('SET TRANSACTION ISOLATION LEVEL REPEATABLE READ');
    $pdo->beginTransaction();
    $contagem = $pdo->prepare("SELECT COUNT(*) FROM ({$sql}) AS registros");
    $contagem->execute($parametros);
    $total = (int) $contagem->fetchColumn();

    $ultima = max(1, (int) ceil($total / $porPagina));
    $pagina = min($pagina, $ultima);
    $inicio = ($pagina - 1) * $porPagina;
    $consulta = $pdo->prepare("{$sql} LIMIT {$porPagina} OFFSET {$inicio}");
    $consulta->execute($parametros);
    $linhas = $consulta->fetchAll(PDO::FETCH_NUM);
    $pdo->commit();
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
  <title><?= escapar($titulo) ?> · VetData</title>
  <link rel="stylesheet" href="estilo.css">
</head>
<body>
  <a href="#conteudo" class="pular">Ir para o conteúdo</a>
  <aside class="lateral">
    <div class="marca">
      <a href="./">VetData</a>
      <p>Clínica Vida Animal</p>
    </div>
    <nav aria-label="Seções do VetData" class="menu">
      <ul class="grupos">
        <?php foreach ($abas as $chave => [$rotulo, $secoes]): ?>
          <li>
            <a class="grupo<?= $chave === $aba ? ' ativo' : '' ?>" href="<?= escapar(endereco($chave)) ?>">
              <?= escapar($rotulo) ?>
            </a>
            <?php if ($chave === $aba): ?>
              <ul class="subsecoes">
                <?php foreach ($secoes as $id => [$nome]): ?>
                  <li>
                    <a href="<?= escapar(endereco($chave, $id)) ?>"<?= $id === $tabela ? ' aria-current="page"' : '' ?>>
                      <?= escapar($nome) ?>
                    </a>
                  </li>
                <?php endforeach; ?>
              </ul>
            <?php endif; ?>
          </li>
        <?php endforeach; ?>
      </ul>
    </nav>
  </aside>

  <main class="conteudo" id="conteudo" tabindex="-1">
    <div class="painel">
      <header class="cabecalho">
        <div>
          <p class="secao"><?= escapar($tituloAba) ?></p>
          <h1><?= escapar($titulo) ?></h1>
        </div>
        <?php if ($buscavel && !$erro): ?>
          <form method="get" role="search" class="busca">
            <input type="hidden" name="aba" value="<?= escapar($aba) ?>">
            <input type="hidden" name="tabela" value="<?= escapar($tabela) ?>">
            <label class="leitor-tela" for="busca">Buscar animal</label>
            <input id="busca" name="busca" type="search" placeholder="Buscar animal" value="<?= escapar($busca) ?>">
            <button type="submit">Buscar</button>
          </form>
        <?php endif; ?>
      </header>

      <?php if ($erro): ?>
        <p class="mensagem" role="alert">Não foi possível carregar as tabelas. Confira se o MariaDB está rodando e se o banco VetData já foi criado.</p>
      <?php elseif ($linhas === []): ?>
        <div class="mensagem">
          <p>Nenhum registro encontrado.</p>
          <?php if ($busca !== ''): ?>
            <a href="<?= escapar(endereco($aba, $tabela)) ?>">Limpar busca</a>
          <?php endif; ?>
        </div>
      <?php else: ?>
        <div class="cartao">
          <div class="area-tabela" tabindex="0" role="region" aria-label="Tabela de <?= escapar($titulo) ?>">
            <table aria-label="<?= escapar($titulo) ?>" class="tabela-<?= escapar($tabela) ?>">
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
          <footer class="rodape-tabela">
            <p><?= escapar($inicio + 1) ?>–<?= escapar($inicio + count($linhas)) ?> de <?= escapar($total) ?></p>
            <?php if ($ultima > 1): ?>
              <nav class="paginacao" aria-label="Paginação">
                <?php if ($pagina > 1): ?>
                  <a href="<?= escapar(endereco($aba, $tabela, $busca, $pagina - 1)) ?>">Anterior</a>
                <?php else: ?>
                  <span aria-disabled="true">Anterior</span>
                <?php endif; ?>
                <?php if ($pagina < $ultima): ?>
                  <a href="<?= escapar(endereco($aba, $tabela, $busca, $pagina + 1)) ?>">Próxima</a>
                <?php else: ?>
                  <span aria-disabled="true">Próxima</span>
                <?php endif; ?>
              </nav>
            <?php endif; ?>
          </footer>
        </div>
      <?php endif; ?>
    </div>
  </main>
</body>
</html>
