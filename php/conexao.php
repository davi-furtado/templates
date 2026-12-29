<?php

declare(strict_types=1);

/**
 * Conexão com o MySQL via PDO, criada uma única vez por requisição.
 * Usa as variáveis de ambiente (compose.yaml) e, sem elas, o padrão do XAMPP.
 */
function conexao(): PDO
{
  static $pdo = null;

  if ($pdo === null) {
    $host = getenv('DB_HOST') ?: '127.0.0.1';
    $banco = getenv('DB_BANCO') ?: 'projeto';
    $pdo = new PDO(
      "mysql:host=$host;dbname=$banco;charset=utf8mb4",
      getenv('DB_USUARIO') ?: 'root',
      getenv('DB_SENHA') ?: '',
      [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false
      ]
    );
  }

  return $pdo;
}
