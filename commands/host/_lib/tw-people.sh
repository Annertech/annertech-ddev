#ddev-generated
#annertech-ddev

. "$(dirname "${BASH_SOURCE[0]}")/tw-curl.sh"

# Fetches Teamwork people (optionally scoped to a project) as v3 JSON.
# Args: $1 (optional) - projectId to scope the people list to.
# Sets PEOPLE_RESPONSE on success; exits on error.
# Requires: TEAMWORK_API_KEY, TEAMWORK_DOMAIN, jq, echo_red/echo_yellow helpers.
tw_fetch_people() {
    local project_id="${1:-}"

    TW_API_KEY="${TEAMWORK_API_KEY:-}"
    if [[ -z "$TW_API_KEY" ]]; then
        echo_red "Error: TEAMWORK_API_KEY environment variable not set"
        exit 1
    fi

    if ! command -v jq &> /dev/null; then
        echo_red "Error: missing dependencies: jq"
        exit 1
    fi

    local url="https://${TEAMWORK_DOMAIN}/projects/api/v3/people.json?pageSize=500&orderBy=namecaseinsensitive"
    if [[ -n "$project_id" ]]; then
        url="${url}&projectIds=${project_id}"
    fi

    echo_yellow "Fetching Teamwork people..."
    PEOPLE_RESPONSE=$(tw_curl -s "$url")

    if [[ -z "$PEOPLE_RESPONSE" ]]; then
        echo_red "Error: Failed to fetch people from API"
        exit 1
    fi

    local error
    error=$(echo "$PEOPLE_RESPONSE" | jq -r '.error // empty')
    if [[ -n "$error" ]]; then
        echo_red "Error fetching people: $error"
        exit 1
    fi
}

# Prompts the user to select a Teamwork person via fzf.
# Args: $1 (optional) - projectId to scope the people list to.
# Sets PERSON_ID and PERSON_NAME on success; exits on error or no selection.
# Requires: TEAMWORK_API_KEY, TEAMWORK_DOMAIN, jq, fzf, echo_red/echo_yellow helpers.
tw_select_person() {
    if ! command -v fzf &> /dev/null; then
        echo_red "Error: missing dependencies: fzf"
        exit 1
    fi

    tw_fetch_people "${1:-}"

    local selection
    selection=$(echo "$PEOPLE_RESPONSE" | \
        jq -r '.people[] | "\(.id)\t\(.firstName) \(.lastName) (\(.email))"' | \
        fzf --reverse --height=50% --header="Select Person" --delimiter=$'\t' --with-nth=2 -1)

    if [[ -z "$selection" ]]; then
        echo_red "No person selected. Aborting."
        exit 0
    fi

    PERSON_ID=$(echo "$selection" | cut -f1)
    PERSON_NAME=$(echo "$selection" | cut -f2-)
}

# Finds one Teamwork person without prompting, for non-interactive runs.
# Args: $1 - projectId (may be empty), $2 - person ID, email or full name (case-insensitive, exact).
# Sets PERSON_ID and PERSON_NAME on success; exits when there is no single match.
tw_find_person() {
    local query="$2"

    tw_fetch_people "${1:-}"

    local matches count
    matches=$(echo "$PEOPLE_RESPONSE" | jq -r --arg q "$query" '
        ($q | ascii_downcase) as $lq
        | .people[]
        | select((.id | tostring) == $q
            or ((.email // "") | ascii_downcase) == $lq
            or ("\(.firstName) \(.lastName)" | ascii_downcase) == $lq)
        | "\(.id)\t\(.firstName) \(.lastName) (\(.email))"')
    count=$(printf '%s' "$matches" | grep -c . || true)

    if [[ "$count" -ne 1 ]]; then
        if [[ "$count" -eq 0 ]]; then
            echo_red "Error: no person matches '$query'. Use their ID, email or full name."
        else
            echo_red "Error: '$query' matches $count people, use their ID or email:"
            echo "$matches" | cut -f2- >&2
        fi
        exit 1
    fi

    PERSON_ID=$(echo "$matches" | cut -f1)
    PERSON_NAME=$(echo "$matches" | cut -f2-)
}
