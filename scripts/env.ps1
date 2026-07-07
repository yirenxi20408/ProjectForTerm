$ProjectRoot = Split-Path -Parent $PSScriptRoot
$ToolsDir = Join-Path $ProjectRoot ".tools"
$JavaHome = Join-Path $ToolsDir "jdk-17.0.16+8"
$MavenHome = Join-Path $ToolsDir "apache-maven-3.9.16"

if (!(Test-Path $JavaHome)) {
  throw "JDK not found at $JavaHome"
}

if (!(Test-Path $MavenHome)) {
  throw "Maven not found at $MavenHome"
}

$env:JAVA_HOME = $JavaHome
$env:MAVEN_HOME = $MavenHome
$env:Path = "$JavaHome\bin;$MavenHome\bin;$env:Path"

Write-Host "Project environment loaded."
Write-Host "JAVA_HOME=$env:JAVA_HOME"
Write-Host "MAVEN_HOME=$env:MAVEN_HOME"

