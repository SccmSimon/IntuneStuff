@{
    # Used by the GitHub Actions workflow and by VS Code (PowerShell extension picks it up automatically).
    # Run locally:  Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
    Severity     = @('Error', 'Warning')

    ExcludeRules = @(
        # Intune Remediations, Win32 app installers and the GUI tools write to the console and the
        # Intune report on purpose. Write-Host is the intended output there.
        'PSAvoidUsingWriteHost'
    )
}
