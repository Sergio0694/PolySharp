# Verifies that the generated polyfills don't make builds non-deterministic, by building a project twice and comparing
# the outputs. String hash codes are randomized per process, so each build must use a new compiler process (which means
# not using the compiler server), or ordering issues in the generator would not show up.

$ErrorActionPreference = 'Stop'

$project = Join-Path $PSScriptRoot 'PolySharp.Tests\PolySharp.Tests.csproj'
$assembly = Join-Path $PSScriptRoot 'PolySharp.Tests\bin\Release\net472\PolySharp.Tests.dll'

$hashes = foreach ($i in 1..2)
{
    dotnet build $project -c Release -f net472 --no-incremental -p:UseSharedCompilation=false | Out-Host

    if ($LASTEXITCODE -ne 0)
    {
        throw 'The build failed.'
    }

    (Get-FileHash $assembly).Hash
}

if ($hashes[0] -ne $hashes[1])
{
    throw "The build is not deterministic, two builds produced different assemblies: $($hashes -join ', ')."
}

Write-Host "The build is deterministic: $($hashes[0])."
