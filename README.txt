SimpleSniper 0.4.8 | WoW Forever 1.60.1 | Test build

INSTALL
Exit WoW. In Battle.net select Forever and use Show in Explorer to locate
the game. Extract the SimpleSniper folder into the Forever client's
Interface/AddOns directory. Check the path ends with
Interface/AddOns/SimpleSniper/SimpleSniper.toc. Enable it at character select.

FIRST TEST
1. Open the Auction House. Drag the panel to move it. /ss toggles it.
2. Pick a slot. Enter an item's exact local name or numeric item ID.
   Wool Cloth (2592), Iron Ore (2772), and common cloth names work without
   cached data. Other uncached names search all returned Auction House pages
   and wait for item data to load. An exact named variant is kept as its own
   search key. Enter an ID when multiple items share a name.
3. Set target 1, budget 1 gold, and a unit cap below the market price.
   Fields for gold, silver and copper are separate. Click Start. Verify
   the resolved name and ID. Watch the search count increase.
4. Stop, enter a price you would actually pay and click Start again.
   For cloth and other commodities, the addon requests a price quote when
   an eligible deal appears. Once verified, review the quantity and price
   per item and press BUY NOW once to spend gold. Forever may require a
   player click to request the quote; in that case press CHECK PRICE,
   then BUY NOW. A changed or expired quote cancels.
   Individual auction buyouts still spend gold on the first BUY NOW press.
   If blocked, check the SimpleSniper chat line for the function name.
   Check mail and gold before retrying.
5. Confirm your gold, mail and progress. The preset should show Finished.
   Use Stop to edit it. Reset totals requires two clicks and restores
   the entire allowance. Editing limits alone retains purchase totals.

SETTINGS
Click the gear beside X. Opening settings stops the active preset.
Choose key, then press an unused keyboard key such as F8. Escape cancels.
Clear removes this character's panel shortcut. Existing WoW bindings
are left alone. The shortcut is active while the panel is visible.
Start enables automatic searches every three seconds, subject to throttling.
The shortcut only buys or confirms. Use WoW's own UI for manual searches.
Match found sound plays on a new deal. Rechecking the same available commodity stays
quiet until there is a gap in matches, a purchase succeeds or you restart.
Purchase sound plays a coin jingle on server-confirmed success only.
Toggle either sound off and on to preview it. Both use Master volume.
If you switch windows, enable WoW's Sound in Background setting.
Click Done and then Start. Keep the Auction House and addon panel open.
A match pauses searches. Expired offers resume the search after a delay.
Stop, closing the panel, leaving the Auction House or combat ends a run.
Use deliberate taps. Never automate input.

BUYING MATERIALS
Open the gear and click the mode to cycle through Single (default),
Smart Bulk and Fixed Batch (enter a maximum, initially 20). Click Done.
These settings apply to every preset on this character.
The Fixed batch limit can be edited in any mode. It applies to Fixed Batch
orders only and is saved for when you select that mode.
Smart Bulk selects cheapest eligible units first, limited by remaining
target, budget, available gold and the price policy. Fixed Batch adds
a per-order limit. Single requests one. All commodity orders require a
player confirmation, with an advance price quote where the game permits it.

Strict each is the default. Forever quotes a total without an itemized
breakdown. To guarantee the cap, the addon assumes all other units could
cost just one copper. This often limits the order to one.
For larger orders, click Price cap to select Batch average. This only
uses listings at or below your cap, rejects changed totals and checks
the quote against your budget. A price shift could leave the same total
with some units above your cap. Use Strict each if that is unacceptable.
Check the quantity and price per item (rounded-up average when buying
multiple items) before pressing BUY NOW. The full cost is checked against
the preset budget before submitting.

LIMITS
* Five slots per character. Budgets are in whole gold per slot. Other
  purchases and other slots do not count against a slot's budget.
* Individual auctions must fit in full. Buyouts only. A named suffix or
  pet variant is eligible only when the exact matching auction key was
  resolved. Numeric item IDs select the base item.
* Only returned listings are checked. Search waits at least three seconds
  and waits for the game's throttle. Searches and price checks can run
  automatically; spending gold always requires the player's click or key.
* Use one buying interface at a time. Disable competing AH addons for
  the first test. A confirmed purchase resumes auto search if the
  target and budget allow. Target 1 finishes after one purchase.
* If confirmation is missing, check your mail and gold. Click Count
  purchase twice if verified successful, or No purchase twice if verified
  failed. Both preserve previous totals. Neither sends another order.
  If unsure, wait. Never retry a purchase with an unknown outcome.
* Older versions saved no pending price or quantity. For an old lock,
  verify the outcome first. Reset totals twice clears ALL slot progress.
  Set the remaining quantity and budget before starting again.
* This is an unofficial test build. Client restrictions always apply.
  If blocked, stop and record the exact message, build, item ID and step.
  Tested against simulated Lua events, not a live game account.
