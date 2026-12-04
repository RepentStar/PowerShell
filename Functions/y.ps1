function y {
	$tmp = (New-TemporaryFile).FullName
	try {
		& yazi.exe @args "--cwd-file=$tmp"
		$cwd = Get-Content -LiteralPath $tmp -Raw -Encoding UTF8
		if ($null -ne $cwd) {
			$cwd = $cwd.TrimEnd([char[]]@("`r", "`n"))
		}
		if ($cwd -and $cwd -ne $PWD.Path -and (Test-Path -LiteralPath $cwd -PathType Container)) {
			Set-Location -LiteralPath (Resolve-Path -LiteralPath $cwd).Path
		}
	} finally {
		Remove-Item -LiteralPath $tmp -Force
	}
}
