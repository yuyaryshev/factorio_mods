data:extend({
  {
    type = "virtual-signal",
    name = "easyltn-block",
    icon = "__EasyLTN__/graphics/icons/block.png",
    icon_size = 32,
    subgroup = data.raw["item-subgroup"]["LTN-signal"] and "LTN-signal" or "virtual-signal",
    order = "z[LTN-signal]-aa[ltn-block]"
  },
})
