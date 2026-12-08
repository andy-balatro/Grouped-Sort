-- Sorting the hand keeps cards that are the same next to each other: of the cards with the same
-- rank and suit, the ones with the same enhancement, seal and edition sit together. Red Seal
-- Steel Kings of Spades end up in one place and Red Seal Gold Kings of Spades in another,
-- instead of the game's order, which only goes by rank and suit and then by when each card was
-- made.

-- Lovely appends this to the game's main.lua, so the block keeps these locals out of the
-- game's and other mods' way.
do
  GroupedSort = {}

  -- Cards without an enhancement, seal or edition go after the ones that have one.
  local NONE = math.huge

  local function enhancement_order(card)
    local center = card.config.center
    if center and center.set == "Enhanced" then return center.order or NONE - 1 end
    return NONE
  end

  local function seal_order(card)
    if not card.seal then return NONE end
    local seal = G.P_SEALS[card.seal]
    return seal and seal.order or NONE - 1
  end

  local function edition_order(card)
    if not card.edition then return NONE end
    local center = card.edition.type and G.P_CENTERS["e_" .. card.edition.type]
    return center and center.order or NONE - 1
  end

  -- The game's sort value (Card:get_nominal): rank and suit. It leaves out two parts the game
  -- adds after them, which split cards that are otherwise the same: the suit a card started in
  -- (a King of Spades that was a King of Hearts before Sigil isn't next to the other Kings of
  -- Spades), and when it was made. The grouping goes between them.
  local function nominal(card, by_suit)
    local mult = by_suit and 1000 or 1
    if card.ability.effect == "Stone Card" then mult = -1000 end
    local base = card.base
    return base.nominal + base.suit_nominal * mult + base.face_nominal
  end

  -- Whether a goes before b when their rank and suit are the same, with the first modifier in
  -- the settings deciding first. The groups are in the game's own order (e.g. the collection's).
  local function groups_before(a, b)
    local first, second = enhancement_order, seal_order
    if GroupedSort.settings.seals_first then first, second = seal_order, enhancement_order end
    local fa, fb = first(a), first(b)
    if fa ~= fb then return fa < fb end
    local sa, sb = second(a), second(b)
    if sa ~= sb then return sa < sb end
    local ea, eb = edition_order(a), edition_order(b)
    if ea ~= eb then return ea < eb end
    return nil
  end

  local function sorter(by_suit, descending)
    return function(a, b)
      local na, nb = nominal(a, by_suit), nominal(b, by_suit)
      if na ~= nb then
        if descending then return na > nb end
        return na < nb
      end
      local before = groups_before(a, b)
      if before ~= nil then return before end
      -- Like the game: the suit they started in, then the order they were made in.
      local oa, ob = a.base.suit_nominal_original or 0, b.base.suit_nominal_original or 0
      if oa ~= ob then
        if descending then return oa > ob end
        return oa < ob
      end
      if descending then return a.unique_val > b.unique_val end
      return a.unique_val < b.unique_val
    end
  end

  local SORTERS = {
    ["desc"] = sorter(false, true),
    ["asc"] = sorter(false, false),
    ["suit desc"] = sorter(true, true),
    ["suit asc"] = sorter(true, false),
  }

  -- Only the hand: its Rank and Suit buttons, and the sorting after each draw.
  local sort_ref = CardArea.sort
  function CardArea:sort(method)
    local sort = SORTERS[method or self.config.sort]
    if not (self == G.hand and GroupedSort.settings.enabled and sort) then return sort_ref(self, method) end
    self.config.sort = method or self.config.sort
    table.sort(self.cards, sort)
  end

  -- Sorts the hand again after a setting changes, the way it was last sorted.
  function GroupedSort.resort()
    if G.hand and G.hand.cards and G.hand.cards[1] then
      G.hand:sort()
      G.hand:align_cards()
    end
  end
end
