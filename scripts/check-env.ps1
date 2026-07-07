. "$PSScriptRoot\env.ps1"

Write-Host ""
Write-Host "Git:"
git --version

Write-Host ""
Write-Host "Node:"
node --version

Write-Host ""
Write-Host "pnpm:"
pnpm --version

Write-Host ""
Write-Host "Java:"
java -version

Write-Host ""
Write-Host "Maven:"
mvn --version

Write-Host ""
Write-Host "Docker:"
docker --version

Write-Host ""
Write-Host "kubectl:"
kubectl version --client

