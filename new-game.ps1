# Makes a new game next to this folder: copies the workspace and Template.rbxl, then opens both.
param([string]$Name, [switch]$NoOpen)
$ErrorActionPreference = "Stop"

if (-not $Name) { $Name = Read-Host "Name of the new game" }
if ($Name -notmatch '^[A-Za-z0-9][A-Za-z0-9 _-]*$') { throw "Use only letters, numbers, spaces, - and _ in the name." }
$Name = $Name.Trim()

$place = Join-Path $PSScriptRoot "Template.rbxl"
if (-not (Test-Path $place)) { throw "Template.rbxl is missing. Save the template place into $PSScriptRoot first." }

$target = Join-Path (Split-Path $PSScriptRoot) $Name
if (Test-Path $target) { throw "$target already exists." }

# sync/ and Packages/ aren't copied: Azul and Wally create them again.
New-Item -ItemType Directory $target | Out-Null
$files = "README.md", ".claude", ".vscode", ".gitignore", ".styluaignore", "package.json", "packages.project.json",
	"rokit.toml", "selene.toml", "selene-std.yml", "stylua.toml", "wally.toml", "wally.lock"
foreach ($file in $files) {
	Copy-Item (Join-Path $PSScriptRoot $file) $target -Recurse
}
$newPlace = Join-Path $target "$Name.rbxl"
Copy-Item $place $newPlace

$slug = $Name.ToLower() -replace '[ _]+', '-'
foreach ($file in "wally.toml", "wally.lock", "package.json", ".claude\CLAUDE.md") {
	$path = Join-Path $target $file
	$text = [IO.File]::ReadAllText($path).Replace("game-template", $slug)
	[IO.File]::WriteAllText($path, $text)
}

Write-Host "Created $target"
Write-Host "Next: run 'azul' in that folder and click Connect in Studio."
if (-not $NoOpen) {
	Start-Process $newPlace
	if (Get-Command code -ErrorAction SilentlyContinue) { code $target }
}
