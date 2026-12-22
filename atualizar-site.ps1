# Gera o pacote do app 6 (PC 399 - RDO) no Experience Builder local e atualiza a pasta app/ do site.
# Pré-requisitos: app 6 publicado no builder local e "npm run build:for-download" rodado em C:\exb\client.
# Uso: powershell -ExecutionPolicy Bypass -File .\atualizar-site.ps1
$ErrorActionPreference = 'Stop'
$site = $PSScriptRoot
$appId = '6'
$pasta = 'app'
# Aplicativo OAuth do ArcGIS com redirecionamento para efficosaneamento.github.io.
# Hoje usa o do EWA 360; ao criar um próprio ("RDO 360 (GitHub Pages)"), troque aqui e gere de novo.
$clientId = 'lNYt5AOFsvNkreve'

$tmp = Join-Path $env:TEMP 'rdo360-pacote'
if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
New-Item -ItemType Directory $tmp | Out-Null

Push-Location C:\exb\server
# production: widgets e shared-code saem do build de produção (client\dist-download), não do "npm start" (client\dist)
$envAnterior = $env:NODE_ENV
$env:NODE_ENV = 'production'
try {
  $js = "const d=require('./src/middlewares/dev/apps/app-download');d.zipApp('$appId',process.argv[1]+'/$pasta.zip','$clientId').then(()=>console.log('pacote ok')).catch(e=>{console.error(e.message);process.exit(1)})"
  node -e $js $tmp
  if ($LASTEXITCODE -ne 0) { throw 'Falha ao gerar o pacote (o app 6 está publicado no builder?)' }
} finally { $env:NODE_ENV = $envAnterior; Pop-Location }

$dest = Join-Path $site $pasta
# guarda a versão anterior (cdn/<N>): quem está com a página aberta (index.html em cache no GitHub Pages)
# continua carregando a versão antiga em vez de dar 404
$anterior = $null; $nomeAnt = $null
$cdnAtual = Join-Path $dest 'cdn'
if (Test-Path $cdnAtual) {
  $ult = Get-ChildItem $cdnAtual -Directory | Where-Object { $_.Name -match '^\d+$' } | Sort-Object { [int]$_.Name } | Select-Object -Last 1
  if ($ult) { $nomeAnt = $ult.Name; $anterior = Join-Path $tmp 'cdn-anterior'; Copy-Item $ult.FullName $anterior -Recurse }
}
if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Expand-Archive -LiteralPath (Join-Path $tmp "$pasta.zip") -DestinationPath $dest
# o pacote às vezes vem com uma pasta raiz: sobe o conteúdo
$itens = Get-ChildItem $dest
if ($itens.Count -eq 1 -and $itens[0].PSIsContainer -and -not (Test-Path (Join-Path $dest 'index.html'))) {
  Get-ChildItem $itens[0].FullName -Force | Move-Item -Destination $dest
  Remove-Item $itens[0].FullName -Recurse -Force
}
if ($anterior -and -not (Test-Path (Join-Path $dest "cdn\$nomeAnt"))) {
  Copy-Item $anterior (Join-Path $dest "cdn\$nomeAnt") -Recurse
  Write-Host "app/ mantém a versão anterior (cdn/$nomeAnt) para quem está com a página aberta"
}
# arquivo do servidor IIS não serve no GitHub Pages
Remove-Item (Join-Path $dest 'web.config') -ErrorAction SilentlyContinue
# sem o código compartilhado o widget do RDO não carrega
if (-not (Get-ChildItem (Join-Path $dest 'cdn') -Recurse -Filter pc399.js | Where-Object { $_.FullName -match 'shared-code' })) {
  throw "pacote sem widgets/shared-code/pc399.js: rode 'npm run build:for-download' em C:\exb\client e tente de novo"
}
Remove-Item $tmp -Recurse -Force
Write-Host "app/ atualizado: $((Get-ChildItem $dest -Recurse -File).Count) arquivos"
Write-Host 'Pronto. Confira e depois: git add -A; git commit -m "Atualização"; git push'