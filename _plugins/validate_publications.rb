# Publications are grouped by year and sorted by their `pubdate` front matter,
# which is either YYYY-MM-DD or YYYY-MM (when the day is unknown). Values are
# compared as strings, so a month-only date sorts after the dated papers of that
# month. Fail the build on a missing or malformed value rather than mis-sorting.
PUBDATE_FORMAT = /\A\d{4}-(0[1-9]|1[0-2])(-(0[1-9]|[12]\d|3[01]))?\z/

Jekyll::Hooks.register :site, :post_read do |site|
  site.collections["publications"].docs.each do |doc|
    pubdate = doc.data["pubdate"]
    # YAML parses an unquoted YYYY-MM-DD as a Date; store it as a string so it
    # sorts together with YYYY-MM values.
    pubdate = doc.data["pubdate"] = pubdate.iso8601 if pubdate.is_a?(Date)
    next if pubdate.is_a?(String) && pubdate.match?(PUBDATE_FORMAT)

    raise Jekyll::Errors::FatalException,
          "#{doc.relative_path}: `pubdate` must be YYYY-MM-DD or YYYY-MM, got #{pubdate.inspect}"
  end
end
