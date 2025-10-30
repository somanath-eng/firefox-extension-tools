#!/bin/bash
echo "FIREFOX PERFORMANCE METRICS"
echo "============================"

# Check if Firefox is running
if pgrep -f firefox > /dev/null; then
    echo "Firefox is RUNNING"
    
    # Check memory usage
    echo -e "\nMemory Usage:"
    ps -o pid,user,%mem,rss,command -C firefox | grep -v grep
    
    # Check process count
    PROCESS_COUNT=$(pgrep -f firefox | wc -l)
    echo -e "\nTotal Firefox processes: $PROCESS_COUNT"
    
    # Calculate total memory
    TOTAL_MEM=$(ps -o rss= -C firefox 2>/dev/null | awk '{sum += $1} END {if (sum) print sum/1024 " MB"; else print "0 MB"}')
    echo "Total memory usage: $TOTAL_MEM"
    
else
    echo "Firefox is NOT running"
    
    # Test startup performance
    echo -e "\nTesting startup performance..."
    time timeout 5s firefox --new-tab about:blank --headless > /dev/null 2>&1
    
    echo -e "\nStartup test completed"
fi

# Check active extensions
echo -e "\nExtension Analysis:"
EXT_COUNT=$(jq -r '[.addons[] | select(.active)] | length' ~/.mozilla/firefox/*.default-release/extensions.json 2>/dev/null || echo "0")
echo "Active extensions: $EXT_COUNT"

# Profile size
echo -e "\nProfile Size:"
du -sh ~/.mozilla/firefox/*.default-release/ 2>/dev/null | head -1 || echo "Profile not found"
