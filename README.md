# GitHub Enterprise Team & Member Automation

This repository contains a Bash script (`add_github_teams.sh`) to automate the creation of teams and assignment of members in a GitHub Enterprise organization.

## Prerequisites
- **GitHub Personal Access Token (PAT)** with `admin:org` scope
- **CSV file** listing teams and members (see below)
- **Azure Cloud Shell** or any Bash environment

## CSV Format
Create a file named `teams.csv` with the following format:

```
team-name,user1,user2,user3,user4,user5
engineering-team-1,hacxuser1_hackx,hacxuser2_hackx,hacxuser3_hackx,hacxuser4_hackx,hacxuser5_hackx
marketing-team-1,hacxuser6_hackx,hacxuser7_hackx,hacxuser8_hackx,hacxuser9_hackx,hacxuser10_hackx
```
- Each row: first column is the team name, next columns are GitHub usernames (up to 5 per team, fewer is fine).

## How to Run in Azure Cloud Shell

1. **Generate a PAT Token**
   - Go to GitHub Enterprise > Settings > Developer settings > Personal access tokens
   - Generate a token with `admin:org` scope

2. **Upload Files to Cloud Shell**
   - Upload `add_github_teams.sh` and `teams.csv` using the Cloud Shell upload feature

3. **Set Your Token**
   ```bash
   export GITHUB_TOKEN=your_token_here
   ```

4. **Edit Script Configuration**
   - Open `add_github_teams.sh` and set:
     - `ORG` to your organization name
     - `GHE_HOST` to your GitHub Enterprise host (e.g. https://api.github.com)
     - `CSV_FILE` to your CSV filename (default: teams.csv)

5. **Make Script Executable**
   ```bash
   chmod +x add_github_teams.sh
   ```

6. **Run the Script**
   ```bash
   ./add_github_teams.sh
   ```

## Script Behavior
- Creates each team if it does not exist
- Adds each listed user to the team
- Skips empty user fields (teams can have fewer than 5 members)
- Prints progress and errors for each operation

## Troubleshooting
- Ensure your PAT has the correct scope
- Check organization and host values
- Review script output for errors

## License
MIT
