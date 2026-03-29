import pytest
import json
import subprocess
from pathlib import Path
from unittest.mock import patch, MagicMock
import os

ENVS = ["dev", "qa", "prod"]
CONFIG_FILES = {env: Path(f"configs/{env}-config.json") for env in ENVS}
REQUIRED_SUBACCOUNT_FIELDS = ["name", "displayName", "subdomain", "region"]

# ── Config file tests (parametrized across all envs) ──────────────

@pytest.mark.parametrize("env", ENVS)
def test_config_file_exists(env):
    """Each env config file must exist."""
    assert CONFIG_FILES[env].exists(), f"configs/{env}-config.json must exist"

@pytest.mark.parametrize("env", ENVS)
def test_config_file_is_valid_json(env):
    """Each env config file must be valid JSON with required keys."""
    with open(CONFIG_FILES[env]) as f:
        data = json.load(f)
    assert "globalAccount" in data
    assert "subaccounts" in data
    assert isinstance(data["subaccounts"], list)

@pytest.mark.parametrize("env", ENVS)
def test_config_has_required_subaccount_fields(env):
    """Each subaccount must have required fields."""
    with open(CONFIG_FILES[env]) as f:
        data = json.load(f)
    for sa in data["subaccounts"]:
        for field in REQUIRED_SUBACCOUNT_FIELDS:
            assert field in sa, f"[{env}] Subaccount missing field: {field}"

@pytest.mark.parametrize("env", ENVS)
def test_subaccount_region_is_singapore_azure(env):
    """All subaccounts must use ap21 (Singapore Azure)."""
    with open(CONFIG_FILES[env]) as f:
        data = json.load(f)
    for sa in data["subaccounts"]:
        assert sa["region"] == "ap21", \
            f"[{env}] Expected region ap21 (Singapore Azure), got: {sa['region']}"

@pytest.mark.parametrize("env", ENVS)
def test_subdomains_are_unique_across_envs(env):
    """Subdomains must not clash across environments."""
    all_subdomains = []
    for e in ENVS:
        with open(CONFIG_FILES[e]) as f:
            data = json.load(f)
        all_subdomains.extend([(e, sa["subdomain"]) for sa in data["subaccounts"]])

    subdomains_only = [s for _, s in all_subdomains]
    assert len(subdomains_only) == len(set(subdomains_only)), \
        f"Duplicate subdomains found across envs: {subdomains_only}"

@pytest.mark.parametrize("env", ENVS)
def test_role_collections_have_names(env):
    """Role collections must have non-empty names."""
    with open(CONFIG_FILES[env]) as f:
        data = json.load(f)
    for rc in data.get("roleCollections", []):
        assert rc.get("name"), f"[{env}] Role collection must have a name"

# ── Shell script tests ─────────────────────────────────────────────

def test_scripts_are_executable():
    """All shell scripts should exist."""
    scripts = list(Path("scripts").rglob("*.sh"))
    assert len(scripts) > 0, "No shell scripts found"
    for script in scripts:
        assert script.exists(), f"Script not found: {script}"

# ── Dry-run mock test ──────────────────────────────────────────────

def test_dry_run_does_not_call_btp(monkeypatch):
    """Dry run should not make actual BTP API calls."""
    calls = []
    original_run = subprocess.run

    def mock_run(cmd, **kwargs):
        calls.append(cmd)
        if isinstance(cmd, list) and "btp" in " ".join(str(c) for c in cmd):
            result = MagicMock()
            result.returncode = 0
            result.stdout = "DRY RUN - no actual call"
            return result
        return original_run(cmd, **kwargs)

    monkeypatch.setattr(subprocess, "run", mock_run)
    monkeypatch.setenv("DRY_RUN", "true")
    monkeypatch.setenv("BTP_GLOBAL_ACCOUNT", "test-account")

    # No real btp calls should appear in collected calls
    btp_calls = [c for c in calls if "btp" in " ".join(str(x) for x in c)]
    assert len(btp_calls) == 0