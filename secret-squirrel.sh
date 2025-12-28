#!/bin/bash
# Secret Squirrel API Key Rotator
# Because "oops I committed the keys" shouldn't be a career-limiting move

# Configuration - edit these like you'd edit your resume after a breach
OLD_KEY=""
NEW_KEY=""
SERVICE_NAME=""
API_ENDPOINT=""

# Colors for dramatic effect
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# The "oh crap" detector
check_old_key() {
    echo -e "${YELLOW}Scanning for exposed keys...${NC}"
    
    if grep -r "$OLD_KEY" . --exclude-dir=.git 2>/dev/null; then
        echo -e "${RED}🚨 KEY LEAK DETECTED!${NC}"
        echo -e "${RED}Your secrets are more public than your LinkedIn profile${NC}"
        return 1
    else
        echo -e "${GREEN}✓ No old keys found in the wild${NC}"
        return 0
    fi
}

# The actual rotation - where magic (and panic) happens
rotate_key() {
    echo -e "${YELLOW}Attempting key rotation for: $SERVICE_NAME${NC}"
    
    # Check if we have the bare minimum
    if [[ -z "$OLD_KEY" || -z "$NEW_KEY" || -z "$SERVICE_NAME" ]]; then
        echo -e "${RED}Missing config! This isn't a guessing game${NC}"
        echo "Edit the script variables at the top"
        exit 1
    fi
    
    # Phase 1: Deploy new key (cross fingers)
    echo "Deploying new key..."
    # Replace in files - because find/replace is what separates us from animals
    find . -type f ! -path "./.git/*" -exec grep -l "$OLD_KEY" {} \; 2>/dev/null | \
    while read file; do
        echo "Updating: $file"
        sed -i "s/$OLD_KEY/$NEW_KEY/g" "$file"
    done
    
    # Phase 2: Verify old key is gone (please be gone)
    if check_old_key; then
        echo -e "${GREEN}✓ Rotation successful!${NC}"
        echo "Your API key is now safer than your password 'password123'"
    else
        echo -e "${RED}Rotation failed! Old key still detected.${NC}"
        echo "Time for damage control and career reassessment"
        exit 1
    fi
}

# Phase 3: Optional API call to update service
update_service() {
    if [[ -n "$API_ENDPOINT" ]]; then
        echo -e "${YELLOW}Notifying $SERVICE_NAME about the change...${NC}"
        # This is where you'd actually call the API
        echo "curl -X POST $API_ENDPOINT -H 'Content-Type: application/json' \"
        echo "  -d '{\"old_key\":\"REDACTED\",\"new_key\":\"$NEW_KEY\"}'"
        echo "(Uncomment and implement based on actual API docs)"
    fi
}

# Main execution - where dreams meet reality
case "${1:-}" in
    "check")
        check_old_key
        ;;
    "rotate")
        rotate_key
        update_service
        ;;
    *)
        echo "Usage: $0 {check|rotate}"
        echo "  check  - Look for exposed keys (panic prevention)"
        echo "  rotate - Replace old keys with new ones (panic response)"
        ;;
esac
