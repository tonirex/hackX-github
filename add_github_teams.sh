#!/usr/bin/env bash
set -euo pipefail

# Configuration
ORG="organization"  # Replace with your organization name
GHE_HOST="https://api.github.com"  # Replace with your GitHub Enterprise host
CSV_FILE="teams.csv"  # Path to your CSV file

# Check if GitHub token is set
if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "ERROR: set GITHUB_TOKEN environment variable (export GITHUB_TOKEN=...)" >&2
  exit 1
fi

# Check if CSV file exists
if [ ! -f "$CSV_FILE" ]; then
  echo "ERROR: CSV file '$CSV_FILE' not found" >&2
  exit 1
fi

API_BASE="$GHE_HOST/api/v3"

# Skip the header line and process each team
tail -n +2 "$CSV_FILE" | while IFS=, read -r team_name user1 user2 user3 user4 user5; do
  echo "Processing team: $team_name"
  
  # Create team
  team_data=$(curl -sS -H "Authorization: token $GITHUB_TOKEN" \
              -H "Accept: application/vnd.github.v3+json" \
              -d "{\"name\":\"$team_name\",\"privacy\":\"closed\"}" \
              "$API_BASE/orgs/$ORG/teams" 2>/dev/null || echo "ERROR")
  
  if [[ "$team_data" == *"ERROR"* ]]; then
    echo "  Team may already exist, trying to fetch..."
    # Try to get the team by name (assuming slug is derived from name)
    team_slug=$(echo "$team_name" | tr '[:upper:] ' '[:lower:]-' | sed 's/[^a-z0-9\-]//g')
    team_data=$(curl -sS -H "Authorization: token $GITHUB_TOKEN" \
                -H "Accept: application/vnd.github.v3+json" \
                "$API_BASE/orgs/$ORG/teams/$team_slug" 2>/dev/null || echo "ERROR")
  fi
  
  # Extract team slug
  team_slug=$(echo "$team_data" | grep -o '"slug":"[^"]*' | cut -d'"' -f4)
  
  if [ -z "$team_slug" ]; then
    echo "  Failed to create or find team: $team_name"
    continue
  fi
  
  echo "  Using team slug: $team_slug"
  
  # Add each user
  for user in "$user1" "$user2" "$user3" "$user4" "$user5"; do
    if [ -n "$user" ]; then
      echo "  Adding user: $user"
      status=$(curl -sS -o /dev/null -w "%{http_code}" \
               -H "Authorization: token $GITHUB_TOKEN" \
               -H "Accept: application/vnd.github.v3+json" \
               -X PUT -d '{"role":"member"}' \
               "$API_BASE/orgs/$ORG/teams/$team_slug/memberships/$user")
      
      if [[ "$status" == 2* ]]; then
        echo "    ✓ Successfully added $user"
      else
        echo "    ✗ Failed to add $user (HTTP $status)"
      fi
      
      # Add a small delay to avoid rate limiting
      sleep 0.5
    fi
  done
  
  echo "Completed team: $team_name"
  echo "------------------------------"
done

echo "All teams processed!"