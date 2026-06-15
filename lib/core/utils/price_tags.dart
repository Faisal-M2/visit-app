/// Tag labels that mark an item as paid, across supported locales. Matched
/// case-insensitively after trimming so a "Paid" badge can be stripped
/// regardless of the active language.
const _paidTagLabels = <String>{'paid', 'يوجد رسوم'};

/// Returns [tags] with any "Paid" tag removed when the item is free (no
/// positive [priceFrom]). Free events were seeded with a "Paid" tag, which
/// contradicts the "Free" price shown elsewhere — this drops it at the source
/// so every card/list/detail render stays consistent.
List<String> tagsForPrice(List<String> tags, double priceFrom) {
  if (priceFrom > 0) return tags;
  return tags
      .where((tag) => !_paidTagLabels.contains(tag.trim().toLowerCase()))
      .toList(growable: false);
}
