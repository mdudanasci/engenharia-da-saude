param(
  [int]$Port = 8765
)

# Servidor estatico simples para abrir o site localmente (sem instalar nada).
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$prefix = "http://localhost:$Port/"

$mime = @{
  '.html' = 'text/html; charset=utf-8'
  '.htm'  = 'text/html; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.js'   = 'application/javascript; charset=utf-8'
  '.json' = 'application/json; charset=utf-8'
  '.webmanifest' = 'application/manifest+json; charset=utf-8'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.jpeg' = 'image/jpeg'
  '.svg'  = 'image/svg+xml'
  '.ico'  = 'image/x-icon'
  '.woff' = 'font/woff'
  '.woff2'= 'font/woff2'
  '.txt'  = 'text/plain; charset=utf-8'
  '.map'  = 'application/json; charset=utf-8'
}

function Send-Response($stream, $status, $contentType, $bytes) {
  $reason = switch ($status) {
    200 { 'OK' }
    304 { 'Not Modified' }
    404 { 'Not Found' }
    405 { 'Method Not Allowed' }
    default { 'OK' }
  }
  $head = "HTTP/1.1 $status $reason`r`n" +
          "Content-Type: $contentType`r`n" +
          "Content-Length: $($bytes.Length)`r`n" +
          "Cache-Control: no-cache`r`n" +
          "Connection: close`r`n`r`n"
  $headBytes = [System.Text.Encoding]::ASCII.GetBytes($head)
  $stream.Write($headBytes, 0, $headBytes.Length)
  if ($bytes.Length -gt 0) { $stream.Write($bytes, 0, $bytes.Length) }
  $stream.Flush()
}

try {
  $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
  $listener.Start()
} catch {
  Write-Host "Nao consegui abrir a porta $Port. Feche o outro servidor e tente de novo." -ForegroundColor Red
  exit 1
}

$pidFile = Join-Path $root '.servidor.pid'
Set-Content -Path $pidFile -Value $PID -Encoding ASCII

Write-Host ""
Write-Host "  Engenharia de Saude" -ForegroundColor Magenta
Write-Host "  Site local: $prefix" -ForegroundColor Cyan
Write-Host "  Pasta: $root"
Write-Host "  Para encerrar: feche esta janela ou use 'Parar servidor.bat'."
Write-Host ""

try {
  while ($true) {
    $client = $null
    try {
      $client = $listener.AcceptTcpClient()
      $client.ReceiveTimeout = 5000
      $stream = $client.GetStream()
      $stream.ReadTimeout = 5000

      $reader = [System.IO.StreamReader]::new($stream, [System.Text.Encoding]::ASCII, $false, 4096, $true)
      $requestLine = $reader.ReadLine()
      if (-not $requestLine) { continue }

      # Descarta cabecalhos
      while ($true) {
        $line = $reader.ReadLine()
        if ($null -eq $line -or $line -eq '') { break }
      }

      $parts = $requestLine -split ' '
      $method = $parts[0]
      $rawPath = if ($parts.Length -ge 2) { $parts[1] } else { '/' }

      if ($method -ne 'GET' -and $method -ne 'HEAD') {
        Send-Response $stream 405 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('Metodo nao permitido'))
        continue
      }

      $path = [System.Uri]::UnescapeDataString($rawPath.Split('?')[0])
      if ($path.EndsWith('/')) { $path += 'index.html' }
      $relative = $path.TrimStart('/').Replace('/', [System.IO.Path]::DirectorySeparatorChar)
      $full = [System.IO.Path]::GetFullPath((Join-Path $root $relative))

      if (-not $full.StartsWith($root, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
        $body = [System.Text.Encoding]::UTF8.GetBytes('404 - Arquivo nao encontrado')
        Send-Response $stream 404 'text/plain; charset=utf-8' $body
        continue
      }

      $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
      $type = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
      $bytes = [System.IO.File]::ReadAllBytes($full)

      if ($method -eq 'HEAD') {
        Send-Response $stream 200 $type (New-Object byte[] 0)
      } else {
        Send-Response $stream 200 $type $bytes
      }
    } catch {
      # Conexao especulativa do navegador ou arquivo em uso: segue em frente.
    } finally {
      if ($client) { try { $client.Close() } catch { } }
    }
  }
} finally {
  try { $listener.Stop() } catch { }
  if (Test-Path -LiteralPath $pidFile) { Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue }
}
