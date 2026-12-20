# rig 0.12 can exit successfully after an advisory update fails.
# Quiet mode leaves warnings on stderr and the report on stdout.
def check-r-report [result: record]: nothing -> nothing {
    if $result.stderr != "" {
        error make --unspanned $result.stderr
    }
    if $result.exit_code != 0 {
        error make --unspanned "rig audit failed"
    }
    let report = try {
        $result.stdout | from json
    } catch {
        error make --unspanned "Invalid rig audit report"
    }
    if $report.known.vulnerabilities == 0 or ($report.not_checked | is-not-empty) {
        error make --unspanned "Incomplete R audit: empty advisory data or unchecked packages"
    }
}

$env.RIG_VULNS = "true"
let root = $env.PWD

let locks = [
    rproj.lock
    bundles/minimal/rproj.lock
    src-shiny/rproj.lock
    cli/Cargo.lock
    src-tauri/Cargo.lock
    scripts/tests/windows-acceptance/Cargo.lock
]

# Finish the other checks even when one project fails.
mut failed = []
for lock in $locks {
    print $"Auditing ($lock)"
    let passed = try {
        cd ($root | path join $lock | path dirname)
        if ($lock | path basename) == rproj.lock {
            # Otherwise rig audit may fall back to the installed library.
            rig proj lock --check
            let result = rig -q audit --json | complete
            print $result.stdout
            check-r-report $result
        } else {
            # Query RustSec without a Cargo installation or crates.io index.
            cargo-audit audit --no-yanked --file Cargo.lock
        }
        true
    } catch {|err|
        print --stderr $err.msg
        false
    }
    if not $passed {
        $failed ++= [$lock]
    }
}
if ($failed | is-not-empty) {
    error make --unspanned $"Audit failed for ($failed | str join ', ')"
}
