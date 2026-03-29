# BTP CLI Automation Scripts

Automate your SAP BTP account provisioning with shell and Python scripts. This project provides idempotent infrastructure-as-code scripts for managing subaccounts, role collections, entitlements, and services on SAP Business Technology Platform (BTP).

Why Python Scripts Instead of Terraform?

While Terraform is a powerful infrastructure-as-code tool, this project uses Python-based shell automation for the following reasons:
Terraform is better suited for large-scale, production-grade infrastructure management, whereas this project emphasizes scripting-based automation and learning.

## 🎯 Features

- **Idempotent Setup Scripts** — Safe to re-run; scripts check if resources exist before creating
- **Dry-Run Mode** — Preview all changes before executing with `--dry-run` flag
- **Subaccount Provisioning** — Automatically create and configure subaccounts
- **Role Management** — Set up role collections and assignments
- **Service Configuration** — Manage service entitlements and plans
- **Comprehensive Logging** — Color-coded output for easy troubleshooting
- **Works with BTP Trial Accounts** — Free to use; fully compatible with trial environments

## 📋 Prerequisites

- **SAP BTP Trial Account** — [Create one here](https://cockpit.btp.cloud.sap)
- **BTP CLI** — Download from [SAP Development Tools](https://tools.hana.ondemand.com/#cloud-btpcli)
- **Node.js** 18+
- **Python** 3.9+
- **jq** — JSON processor (`brew install jq` or `apt-get install jq`)
- **Git**
- **Bash/Zsh** (Linux, Mac, WSL on Windows)

## 🚀 Quick Start

### 1. Install BTP CLI

```bash
# Linux / WSL
curl -LO https://tools.hana.ondemand.com/additional/btp-cli-linux-amd64-latest.tar.gz
tar -xzf btp-cli-linux-amd64-latest.tar.gz
sudo mv btp /usr/local/bin/
btp --version

# Mac (download darwin-amd64 or darwin-arm64 from SAP tools page)
# Windows (download and add to PATH)
```

### 2. Login to BTP CLI

```bash
# Interactive login (opens browser for SSO)
btp login

# Verify login
btp --info
```

### 3. Configure Your Environment

Copy the example environment file and fill in your BTP credentials:

```bash
cp .env.example .env
# Edit .env with your BTP global account and credentials
```

Edit `configs/dev-config.json` with your desired subaccount, role, and service configurations.

### 4. Preview Changes (Dry-Run)

```bash
# Run with --dry-run to see what will be created
make setup-all --dry-run
```

### 5. Execute Setup

```bash
# Create subaccounts, roles, and configure services
make setup-all
```

## 📁 Project Structure

```
btp-cli-automation/
├── scripts/
│   ├── main.py                 # Python orchestrator
│   ├── subaccount/
│   │   └── create-subaccount.sh
│   ├── security/
│   │   └── setup-roles.sh
│   ├── services/              # Service management scripts
│   └── utils/
│       └── logger.sh           # Logging utilities
├── configs/
│   ├── dev-config.json         # Development configuration
│   ├── qa-config.json          # QA configuration
│   └── prod-config.json        # Production configuration
├── tests/
│   └── test_main.py            # Unit tests
├── .env.example                # Environment template
├── .gitignore                  # Git ignore rules
├── Makefile                    # Build automation
└── README.md                   # This file
```

## ⚙️ Configuration

### Environment Variables (.env)

```env
BTP_GLOBAL_ACCOUNT=your-global-account-subdomain
BTP_USER=your-email@example.com
BTP_PASSWORD=your-password-or-api-token
BTP_REGION=us10
DRY_RUN=true
```

### Configuration Files (configs/\*.json)

Each config file defines:

```json
{
  "globalAccount": "your-global-account-subdomain",
  "region": "us10",
  "subaccounts": [
    {
      "name": "dev-subaccount",
      "displayName": "Development",
      "subdomain": "dev-sa-yourname",
      "region": "us10",
      "description": "Development subaccount",
      "labels": {
        "environment": "dev",
        "team": "platform"
      }
    }
  ],
  "roleCollections": [
    {
      "name": "CustomDeveloperRole",
      "description": "Custom developer permissions",
      "roles": ["Subaccount Viewer", "Cloud Connector Administrator"]
    }
  ],
  "entitlements": [
    {
      "serviceName": "destination",
      "plan": "lite",
      "quota": 1
    }
  ]
}
```

## 📦 Available Commands

### Using Make

```bash
# Setup all infrastructure
make setup-all

# Dry-run preview
DRY_RUN=true make setup-all

# Create subaccounts only
make create-subaccounts

# Setup role collections
make setup-roles

# Run tests
make test

# Clean up (removes compiled files)
make clean
```

### Using Python Directly

```bash
# Preview all changes
python scripts/main.py --dry-run --global-account your-account

# Execute setup
python scripts/main.py --global-account your-account

# Run specific step
python scripts/main.py --global-account your-account --step subaccounts
```

### Using Shell Scripts Directly

```bash
# Create subaccounts
bash scripts/subaccount/create-subaccount.sh configs/dev-config.json

# Setup roles
bash scripts/security/setup-roles.sh configs/dev-config.json
```

## 🧪 Testing

Run the test suite:

```bash
make test
```

Tests validate:

- Configuration file parsing
- BTP CLI availability
- Script syntax and logic

## 📝 Logging

All scripts use color-coded logging:

- `[OK]` — Successful operation (green)
- `[INFO]` — Information message (blue)
- `[WARN]` — Warning message (yellow)
- `[ERROR]` — Error occurred (red)
- `[DRY-RUN]` — Would execute in dry-run mode (yellow)

## ✅ Best Practices

1. **Always Use Dry-Run First** — Preview changes before executing:

   ```bash
   DRY_RUN=true make setup-all
   ```

2. **Version Control Configs** — Keep `configs/*.json` in git (no secrets)

3. **Use .env for Secrets** — Never commit `.env` files with credentials

4. **Idempotent Scripts** — Scripts check for existing resources and skip creation

5. **Test in Dev First** — Use `dev-config.json` before applying to production

## ⚠️ BTP Trial Account Considerations

- **Free to Use** — BTP CLI is completely free with trial accounts
- **Limited Subaccounts** — Trial gives 1 pre-created subaccount; additional creation may fail
- **Use Dry-Run Mode** — Showcase the scripts without needing real trial resources
- **Role Collections** — Full support in trial
- **Entitlements** — Read-mode support; assignments depend on trial entitlements
- **Account Expiry** — Trial accounts expire after 90 days

## 🐛 Troubleshooting

### "Not logged in to BTP CLI"

```bash
btp login
btp --info  # Verify login
```

### "Config file not found"

Ensure you're in the project root directory:

```bash
pwd  # Should end with /btp-cli-automation
ls configs/dev-config.json
```

### "jq: command not found"

Install jq:

```bash
# macOS
brew install jq

# Ubuntu/Debian
sudo apt-get install jq

# CentOS/RHEL
sudo yum install jq
```

### "BTP_GLOBAL_ACCOUNT env variable is required"

Set the environment variable:

```bash
export BTP_GLOBAL_ACCOUNT=your-global-account-subdomain
# Or add to .env file
```

## 📚 Learning Resources

- [SAP BTP CLI Documentation](https://help.sap.com/doc/fc1e6f4849b949269144b1b376e1e13a/Cloud/en-US/index.html)
- [BTP Cockpit](https://cockpit.btp.cloud.sap)
- [SAP BTP Free Tier](https://www.sap.com/products/btp/free-tier.html)
- [Infrastructure as Code with BTP](https://blogs.sap.com)

## 📄 License

This project is open source and available under the MIT License.

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📞 Support

For issues or questions:

- Check the [Troubleshooting](#-troubleshooting) section
- Review [SAP BTP CLI Documentation](https://help.sap.com/doc/fc1e6f4849b949269144b1b376e1e13a/Cloud/en-US/index.html)
- Open an issue on GitHub

---

**Happy automating! 🚀**
