# fix-stackbase-2.ps1 — segunda ronda de fixes (lint verde):
# 1) quita archivos colados (patch + AGENTS.md anidado)  2) .gitattributes LF
# 3) biome.json con ignores + lineEnding lf  4) BOM de todos los textos
# 5) format + renormalize  6) commit + push
$ErrorActionPreference = "Stop"
$root = Join-Path $env:USERPROFILE "Projects\stackbase"
Set-Location $root

# --- 1. Quitar archivos que no van en el repo ---
git rm --cached -q stackbase-fixes.patch 2>$null
Remove-Item "stackbase-fixes.patch" -ErrorAction SilentlyContinue
git rm -q --cached "apps/web/AGENTS.md" 2>$null
Remove-Item "apps\web\AGENTS.md" -ErrorAction SilentlyContinue
Write-Host "archivos colados eliminados"

# --- 2. .gitattributes: LF en todo (evita el problema CRLF de Windows) ---
$lf = "* text=auto eol=lf`n"
[System.IO.File]::WriteAllText("$root\.gitattributes", $lf, [System.Text.UTF8Encoding]::new($false))
Write-Host "escrito: .gitattributes"

# --- 3. biome.json con ignores de artefactos + lineEnding lf ---
$biome = @'
{
  "$schema": "https://biomejs.dev/schemas/1.9.0/schema.json",
  "organizeImports": { "enabled": true },
  "files": { "ignore": ["**/.next/**", "**/.turbo/**", "**/dist/**", "**/coverage/**", "**/node_modules/**"] },
  "linter": { "enabled": true, "rules": { "recommended": true } },
  "formatter": { "enabled": true, "indentStyle": "space", "lineWidth": 100, "lineEnding": "lf" }
}
'@
[System.IO.File]::WriteAllText("$root\biome.json", $biome, [System.Text.UTF8Encoding]::new($false))
Write-Host "escrito: biome.json"

# --- 4. Quitar BOM de TODOS los archivos de texto del repo ---
$exts = ".json", ".ts", ".tsx", ".md", ".yaml", ".yml", ".js", ".mjs", ".css"
Get-ChildItem -Recurse -File | Where-Object {
  $_.FullName -notmatch 'node_modules|\.next|\.turbo|\\dist\\|\\coverage\\|\\.git\\' -and $exts -contains $_.Extension
} | ForEach-Object {
  $b = [System.IO.File]::ReadAllBytes($_.FullName)
  if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
    [System.IO.File]::WriteAllBytes($_.FullName, $b[3..($b.Length - 1)])
    Write-Host "BOM quitado: $($_.FullName.Substring($root.Length + 1))"
  }
}

# --- 5. Formatear (biome convierte CRLF->LF), renormalizar y preparar commit ---
pnpm exec biome check --write .
git add --renormalize .
git add -A

# --- 6. Verificar y commitear ---
Write-Host "`n=== LINT ==="
pnpm lint
$staged = git diff --cached --name-only
if ($staged) {
  git commit -m "fix: enforce LF line endings, biome ignores build artifacts, strip remaining BOMs, remove stray files"
  git push
  Write-Host "`nCommit + push listos."
} else {
  Write-Host "`nSin cambios que commitear."
}