# mdbook renderer wrapper for mdbook-pdf on Windows (Windows PowerShell / pwsh).
#
# mdbook-pdf always writes `output.pdf` in the destination directory and has no
# option to change the filename (upstream issue #21). This wrapper forwards the
# RenderContext JSON from stdin to mdbook-pdf and renames the result to
# `baochip-1x.pdf`.
#
# mdbook invokes the renderer with the destination directory (book/pdf) as the
# working directory. To use this on Windows, override the renderer command
# (mdbook has no per-OS config branching):
#
#   $env:MDBOOK_OUTPUT__PDF__COMMAND = "powershell -NoProfile -ExecutionPolicy Bypass -File ../../pdf-render.ps1"
#   mdbook build
#
# (The `../../` is relative to the destination dir, e.g. docs/book/pdf ->
# docs/pdf-render.ps1, assuming the default `book` build dir.)

$ErrorActionPreference = 'Stop'

$mdbookPdf = Get-Command mdbook-pdf -ErrorAction SilentlyContinue
if (-not $mdbookPdf) {
    # Matches `optional = true` in book.toml for machines that only build HTML.
    # Drain stdin so mdbook does not warn about a broken pipe (optional = true).
    try {
        $stdin = [Console]::OpenStandardInput()
        $buf = New-Object byte[] 4096
        while ($stdin.Read($buf, 0, $buf.Length) -gt 0) {}
    } catch {}
    [Console]::Error.WriteLine('mdbook-pdf not found; skipping PDF generation')
    exit 0
}

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $mdbookPdf.Path
$psi.WorkingDirectory = (Get-Location).Path
$psi.UseShellExecute = $false
$psi.RedirectStandardInput = $true

$proc = [System.Diagnostics.Process]::Start($psi)
try {
    $inStream = [Console]::OpenStandardInput()
    $inStream.CopyTo($proc.StandardInput.BaseStream)
} finally {
    $proc.StandardInput.Close()
}
$proc.WaitForExit()

if ($proc.ExitCode -ne 0) {
    [Console]::Error.WriteLine("mdbook-pdf exited with code $($proc.ExitCode)")
    exit $proc.ExitCode
}

if (Test-Path -LiteralPath 'output.pdf') {
    Move-Item -LiteralPath 'output.pdf' -Destination 'baochip-1x.pdf' -Force
}
