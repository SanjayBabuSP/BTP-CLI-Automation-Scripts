import argparse
import subprocess
import sys
from pathlib import Path
import os

SCRIPTS_DIR = Path(__file__).parent

STEPS = {
    "subaccounts": SCRIPTS_DIR / "subaccount" / "create-subaccount.sh",
    "roles":       SCRIPTS_DIR / "security" / "setup-roles.sh",
}

def run_script(script_path: Path, config_file: str) -> bool:
    print("=" * 60)
    print(f"Running: {script_path}")
    print("=" * 60)
    result = subprocess.run(["bash", str(script_path), config_file])
    if result.returncode == 0:
        print(f"[OK]   Step completed: {script_path.stem}")
        return True
    else:
        print(f"[FAIL] Step failed: {script_path.stem}")
        return False

def main():
    parser = argparse.ArgumentParser(description="BTP CLI Automation")
    parser.add_argument("--global-account", required=True)
    parser.add_argument("--step", choices=list(STEPS.keys()), help="Run a single step")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--env", default="dev", choices=["dev", "qa", "prod"], help="Target environment")
    parser.add_argument("--config", default=None, help="Override config file path")
    args = parser.parse_args()

    # Resolve config file: explicit --config overrides --env
    config_file = args.config or f"configs/{args.env}-config.json"

    if not Path(config_file).exists():
        print(f"[ERROR] Config file not found: {config_file}")
        sys.exit(1)

    os.environ["BTP_GLOBAL_ACCOUNT"] = args.global_account
    if args.dry_run:
        os.environ["DRY_RUN"] = "true"
        print("\n⚠️  DRY-RUN MODE — no changes will be made\n")

    steps_to_run = {args.step: STEPS[args.step]} if args.step else STEPS
    failed = []

    for name, script in steps_to_run.items():
        ok = run_script(script, config_file)
        if not ok:
            failed.append(name)

    if failed:
        print(f"\nFailed steps: {', '.join(failed)}")
        sys.exit(1)
    else:
        print("\nAll steps completed successfully!")

if __name__ == "__main__":
    main()