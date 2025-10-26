# Start-Local.ps1
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $root

Write-Host "`n=== ⚖️ Legal CRM — One-Click Start ===`n"

# Check Docker Desktop
Write-Host "🐳 Checking Docker Desktop..."
try {
    docker info | Out-Null
    Write-Host "✅ Docker is running.`n"
} catch {
    Write-Host "❌ Docker is not running. Please start Docker Desktop and rerun this script."
    exit 1
}

# Start PostgreSQL
Write-Host "📦 Starting PostgreSQL container..."
docker compose up -d db

Write-Host "⏳ Waiting for PostgreSQL to be ready..."
$retries = 20
$count = 0
while ($count -lt $retries) {
    try {
        docker exec $(docker ps -qf "name=db") pg_isready -U postgres | Out-Null
        break
    } catch {
        Start-Sleep -Seconds 2
        $count++
    }
}

# Run Prisma migrations
Write-Host "🔧 Running database migrations..."
Set-Location apps/api
npx prisma generate
npx prisma migrate deploy
Set-Location ../..

# Start API and Web servers
Write-Host "`n🚀 Launching API and Web servers..."
Start-Process -FilePath "npm" -ArgumentList "run","dev" -WorkingDirectory "apps/api" -NoNewWindow
Start-Process -FilePath "npm" -ArgumentList "run","dev" -WorkingDirectory "apps/web" -NoNewWindow

Write-Host "`n✅ All systems running!"
Write-Host "   API:  http://localhost:4000"
Write-Host "   Web:  http://localhost:3000"
Write-Host "`n🛑 To stop all: Press Ctrl+C in running terminals"
Write-Host "`n=== ⚖️ Legal CRM Ready ===`n"

const workspace = require('./index.js');
workspace.startDev(); // Start both API and web servers
workspace.install(); // Install all dependencies