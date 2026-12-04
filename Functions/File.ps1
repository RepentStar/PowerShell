function File {
    param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline=$true)]
        [string]$LiteralPath
    )
    process {
        Get-Item -LiteralPath $LiteralPath | Format-List *
    }
}
