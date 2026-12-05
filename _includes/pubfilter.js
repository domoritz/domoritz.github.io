(function() {
  // Facets and the number of buckets shown for each.
  var FACETS = { venue_tags: 5, authors: 6, tags: 6, type: 5, awards: 5 };
  var FIELDS = Object.keys(FACETS).concat("highlight");

  var data = JSON.parse(document.getElementById("pub-data").textContent);

  data.forEach(function(item) {
    item.highlight = item.highlight ? ["Yes"] : [];
    item.authors = (item.authors || []).filter(function(d) {
      return d !== "Dominik Moritz";
    });
    FIELDS.forEach(function(field) {
      item[field] = item[field] || [];
    });
  });

  var facetsElem = document.getElementById("facets");
  var clearElem = document.getElementById("clear-filters");
  var highlightElem = document.getElementById("highlight");
  var ftSearch = document.getElementById("ft-search");

  // This script must stay above the publications so that the facets render
  // before the list is painted. The publications are therefore only available
  // once the document has been parsed.
  var pubElems = null;
  var yearElems = null;

  // get default search from URL
  var hash = decodeURIComponent(window.location.hash.substr(1));

  var filters = hash.split("&").reduce(function(res, item) {
    var [key, value] = item.split("=");
    if (value && FIELDS.indexOf(key) >= 0) {
      (res[key] = res[key] || []).push(value);
    }
    return res;
  }, {});

  var query = { filters: filters };

  // Lowercase and strip diacritics so that "peter" matches "Péter".
  function normalize(str) {
    return str
      .normalize("NFD")
      .replace(/[̀-ͯ]/g, "")
      .toLowerCase();
  }

  // The text that is searched: what is visible plus the facets and abstract.
  function searchText(item) {
    if (item.text === undefined) {
      var parts = [];
      item.element
        .querySelectorAll("h3, .authors, .venue, .description, .share, .awards")
        .forEach(function(el) {
          parts.push(el.textContent);
        });
      FIELDS.forEach(function(field) {
        parts.push(item[field].join(" "));
      });
      parts.push(item.content || "");
      item.text = normalize(parts.join(" "));
    }
    return item.text;
  }

  // Abstracts are large and only needed for search, so load them on demand.
  var abstractsRequested = false;
  function loadAbstracts() {
    if (abstractsRequested) {
      return;
    }
    abstractsRequested = true;
    fetch("{{ '/publications/abstracts.json' | relative_url }}")
      .then(function(response) {
        return response.json();
      })
      .then(function(abstracts) {
        data.forEach(function(item) {
          item.content = abstracts[item.id];
          delete item.text;
        });
        if (query.query) {
          search();
        }
      })
      .catch(function() {
        // Search still works on titles, authors, and tags.
        abstractsRequested = false;
      });
  }

  function matches(item, terms) {
    for (var field in query.filters) {
      for (var i = 0; i < query.filters[field].length; i++) {
        if (item[field].indexOf(query.filters[field][i]) < 0) {
          return false;
        }
      }
    }
    if (terms.length) {
      var text = searchText(item);
      for (var j = 0; j < terms.length; j++) {
        if (text.indexOf(terms[j]) < 0) {
          return false;
        }
      }
    }
    return true;
  }

  function toggleFilter(id, key) {
    var values = query.filters[id] || [];
    var index = values.indexOf(key);
    if (index >= 0) {
      values.splice(index, 1);
    } else {
      values.push(key);
    }
    if (values.length) {
      query.filters[id] = values;
    } else {
      delete query.filters[id];
    }
    search();
  }

  function setAggs(items) {
    facetsElem.querySelectorAll(".facet").forEach(function(facet) {
      var id = facet.getAttribute("id");
      var selected = query.filters[id] || [];

      // Start from all values so that the facets keep their height when
      // filtering; values without matches are listed with a count of zero.
      var counts = {};
      data.forEach(function(item) {
        item[id].forEach(function(key) {
          counts[key] = 0;
        });
      });
      items.forEach(function(item) {
        item[id].forEach(function(key) {
          counts[key]++;
        });
      });

      // selected first, then by count, then alphabetically
      var buckets = Object.keys(counts)
        .map(function(key) {
          return {
            key: key,
            doc_count: counts[key],
            in_query: selected.indexOf(key) >= 0
          };
        })
        .sort(function(a, b) {
          return (
            b.in_query - a.in_query ||
            b.doc_count - a.doc_count ||
            (a.key < b.key ? -1 : 1)
          );
        })
        .slice(0, FACETS[id]);

      var el = facet.querySelector("ul");

      // The list is rebuilt, so remember which value has keyboard focus.
      var active = document.activeElement;
      var focusedKey = el.contains(active) ? active.getAttribute("data-key") : null;

      el.textContent = buckets.length ? "" : "Empty";

      var maxDocCount = Math.max.apply(
        null,
        buckets.map(function(bucket) {
          return bucket.doc_count;
        })
      );

      buckets.forEach(function(bucket) {
        var child = document.createElement("li");
        child.classList.toggle("in-query", bucket.in_query);

        var button = document.createElement("button");
        button.type = "button";
        button.setAttribute("data-key", bucket.key);
        button.setAttribute("aria-pressed", bucket.in_query);
        button.onclick = function() {
          toggleFilter(id, bucket.key);
        };
        child.appendChild(button);

        var label = document.createElement("span");
        label.classList.add("label");
        button.appendChild(label);

        var text = document.createElement("span");
        text.classList.add("limited");
        text.textContent = bucket.key;
        text.setAttribute("title", bucket.key);
        var number = document.createElement("span");
        number.classList.add("cnt");
        number.textContent = " (" + bucket.doc_count + ")";
        label.appendChild(text);
        label.appendChild(number);

        var barFull = document.createElement("span");
        barFull.classList.add("bar-full");
        button.appendChild(barFull);

        var bar = document.createElement("span");
        bar.classList.add("bar");
        bar.style.width = (bucket.doc_count / maxDocCount) * 100 + "%";
        barFull.appendChild(bar);

        el.appendChild(child);

        if (bucket.key === focusedKey) {
          button.focus();
        }
      });
    });
  }

  function search() {
    // Search needs the publication elements, which exist once the page is parsed.
    var terms = pubElems && query.query ? normalize(query.query).split(/\s+/).filter(Boolean) : [];

    var visibleYears = {};
    var items = data.filter(function(item) {
      var visible = matches(item, terms);
      if (visible) {
        visibleYears[item.year] = true;
      }
      if (item.element) {
        item.element.classList.toggle("hidden", !visible);
      }
      return visible;
    });

    setAggs(items);

    document.getElementById("count_hidden").textContent = data.length - items.length;
    document.getElementById("count_total").textContent = data.length;

    if (yearElems) {
      yearElems.forEach(function(element) {
        element.classList.toggle("hidden", !(element.id.substr(1) in visibleYears));
      });
    }

    // show or hide notification about filtered papers
    var filtered = Object.keys(query.filters).length || query.query;
    clearElem.classList.toggle("hidden", !filtered);

    highlightElem.checked = !!query.filters.highlight;
  }

  ftSearch.onfocus = loadAbstracts;
  ftSearch.oninput = function() {
    loadAbstracts();
    query.query = ftSearch.value.trim();
    search();
  };

  highlightElem.onchange = function() {
    toggleFilter("highlight", "Yes");
  };

  clearElem.onclick = function() {
    query = { filters: {} };
    ftSearch.value = "";
    search();
  };

  search();

  facetsElem.classList.remove("hidden");
  document.getElementById("only-highlight").classList.remove("hidden");

  document.addEventListener("DOMContentLoaded", function() {
    pubElems = document.querySelectorAll(".publication");
    yearElems = document.querySelectorAll(".year");
    pubElems.forEach(function(element, i) {
      data[i].element = element;
    });
    // The browser may have restored a search term, e.g. on back navigation.
    if (ftSearch.value.trim()) {
      loadAbstracts();
      query.query = ftSearch.value.trim();
    }
    search();
  });
})();
