---
name: deal-hunter
description: Hunts the entire internet for crazy deals, price errors, cart glitches, and 70%+ clearance drops on anything.
---

# Deal Hunter & Price Glitch Skill

Whenever the user invokes `/deal-hunter` or asks to find deals, price errors, or glitches:

1. **Run the Live Feed Scraper First:**
   Execute `Find-Deals.ps1` (located alongside this `SKILL.md`) in PowerShell to pull real-time Reddit, Slickdeals, OzBargain, and HotUKDeals feeds:
   ```powershell
   powershell -ExecutionPolicy Bypass -File ".\Find-Deals.ps1" -Query "$ARGUMENTS"
   ```
   *(Omit `-Query` if no item was specified, or add `-GlitchesOnly` if they only want price errors.)*

2. **Deep Web Glitch & Outlet Search:**
   Supplement the script output by searching the web for:
   - `"<item>" ("price error" OR "price mistake" OR "glitch" OR "clearance")`
   - Regional & global deal hubs (OneDayOnly, Takealot Daily Deals, MyBroadband, Slickdeals, Amazon Warehouse).

3. **Verify & Present:**
   Filter out fake 0-review scam sellers and list the top deals with **[GLITCH / DEAL TAG]**, **Price & Discount %**, and **Direct Clickable URL**.
