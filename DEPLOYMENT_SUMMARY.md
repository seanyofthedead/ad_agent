# Advertising Agents Deployment Summary

## Deployment Status: COMPLETE

Deployment completed per the AWS Launch Deployment Plan. All validation and tests passed.

## Access Information

| Resource | Value |
|----------|-------|
| **UI URL** | https://d3dc3dxazeb18k.cloudfront.net |
| **Demo Email** | peder@example.com |
| **Demo Password** | ae4GTkjMbDWv |
| **Stack Prefix** | adagent |
| **Unique ID** | ts33ae |
| **Region** | us-east-1 |
| **Profile** | cursor-cli-user |

## Validation Completed

- [x] CloudFormation stacks: CREATE_COMPLETE (adagent-infrastructure-core, adagent-infrastructure-services, adagent-advertising-kb, adagent-advertising-advertisingdata-ds)
- [x] AgentCore runtimes: 1 runtime (adagent_adfabricagent_ts33ae) - READY
- [x] Knowledge base: Deployed
- [x] CloudFront URL: Loads and displays login page
- [x] Local agent tests: MediaPlanningAgent, CampaignOptimizationAgent, CreativeSelectionAgent - all passed

## Budget and Cost Monitoring

A budget config file (`.budget-config.json`) is provided. Create the budget with a dynamic
start date (UTC midnight of the day you run the command):

```bash
today_utc="$(date -u +%Y-%m-%dT00:00:00Z)"
tmp_budget_file="$(mktemp)"
jq --arg start "$today_utc" '.TimePeriod.Start = $start' .budget-config.json > "$tmp_budget_file"

aws budgets create-budget \
  --account-id 292085144804 \
  --budget "file://$tmp_budget_file" \
  --profile cursor-cli-user

rm -f "$tmp_budget_file"
```

Or create via AWS Console: [AWS Budgets](https://console.aws.amazon.com/billing/home#/budgets)

## Cleanup Command (When Finished Testing)

Run from WSL at project root:

```bash
cd /mnt/c/Users/peder/Documents/ad_agent
export PATH="$(pwd)/.tools/bin:/mnt/c/Program Files/Amazon/AWSCLIV2:$PATH"
export AWS_PROFILE=cursor-cli-user

./scripts/deploy-ecosystem.sh \
  --cleanup \
  --stack-prefix adagent \
  --region us-east-1 \
  --profile cursor-cli-user \
  --unique-id ts33ae
```

**Note:** Cleanup removes all deployed resources. Use only when finished testing.

## WSL Prerequisites (For Future Deployments)

If deploying again from WSL, run once:

```bash
sudo apt-get update && sudo apt-get install -y python3-venv python3-pip jq unzip
```

Then use `deploy-wrapper.sh` or the full deploy command.
