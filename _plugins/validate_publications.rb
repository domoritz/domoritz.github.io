# Publications are grouped and sorted by their `month` (YYYY-MM) front matter.
# Fail the build if it is missing or malformed, rather than silently mis-sorting.
Jekyll::Hooks.register :site, :post_read do |site|
  site.collections["publications"].docs.each do |doc|
    month = doc.data["month"]
    next if month.is_a?(String) && month.match?(/\A\d{4}-(0[1-9]|1[0-2])\z/)

    raise Jekyll::Errors::FatalException,
          "#{doc.relative_path}: `month` must be YYYY-MM, got #{month.inspect}"
  end
end
