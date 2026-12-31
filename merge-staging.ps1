param([string]$Message)

Push-Location -LiteralPath $PSScriptRoot
try {
    $branch = git branch --show-current
    if ($LASTEXITCODE -ne 0 -or $branch -ne 'staging') {
        throw 'Run this script from the staging branch.'
    }

    git add .
    if ($LASTEXITCODE -ne 0) { throw 'Could not stage the changes.' }

    git diff --cached --quiet
    $diffExitCode = $LASTEXITCODE
    if ($diffExitCode -gt 1) { throw 'Could not check the staged changes.' }

    if ($diffExitCode -eq 1) {
        if ([string]::IsNullOrWhiteSpace($Message)) {
            $Message = Read-Host 'Commit message'
        }
        if ([string]::IsNullOrWhiteSpace($Message)) {
            throw 'Enter a commit message to continue.'
        }

        git commit -m $Message
        if ($LASTEXITCODE -ne 0) { throw 'The commit failed. Staging was not pushed.' }
    }

    git push origin staging
    if ($LASTEXITCODE -ne 0) { throw 'The push failed. Main was not changed.' }

    git switch main
    if ($LASTEXITCODE -ne 0) { throw 'Could not switch to main.' }

    try {
        git merge --ff-only staging
        if ($LASTEXITCODE -ne 0) { throw 'Could not fast-forward main. Review the branches before merging.' }
    } finally {
        git switch staging
        if ($LASTEXITCODE -ne 0) { throw 'Could not switch back to staging.' }
    }
} finally {
    Pop-Location
}
