# Publications are grouped by year and sorted by their `date` front matter
# (YYYY-MM-DD). Jekyll rejects malformed dates itself, but a missing date would
# silently default to the build time and sort the paper to the top.
Jekyll::Hooks.register :site, :post_read do |site|
  site.collections["publications"].docs.each do |doc|
    next if doc.data.key?("date")

    raise Jekyll::Errors::FatalException,
          "#{doc.relative_path}: missing `date` (YYYY-MM-DD)"
  end
end
