---
layout: page
permalink: /publications/
title: Publications
class: pubs
---

{:.hidden}
# Publications

{% assign sorted_pubs = site.publications | sort: "date" | reverse %}
{% assign pubyears = sorted_pubs | group_by_exp: "pub", "pub.date | date: '%Y'" %}

{% comment %}
Facet data for the filters, in the same order as the publications below.
Abstracts are only needed for search and are loaded on demand from abstracts.json.
{% endcomment %}
{% capture pub_data %}[{% for year in pubyears %}{% for pub in year.items %}{"id":{{ pub.slug | jsonify }},"year":{{ year.name | plus: 0 }}{% if pub.authors %},"authors":{{ pub.authors | jsonify }}{% endif %}{% if pub.awards %},"awards":{{ pub.awards | jsonify }}{% endif %}{% if pub.tags %},"tags":{{ pub.tags | jsonify }}{% endif %}{% if pub.type %},"type":{{ pub.type | jsonify }}{% endif %}{% if pub.venue_tags %},"venue_tags":{{ pub.venue_tags | jsonify }}{% endif %}{% if pub.highlight %},"highlight":true{% endif %}}{% unless forloop.last %},{% endunless %}{% endfor %}{% unless forloop.last %},{% endunless %}{% endfor %}]{% endcapture %}
<script type="application/json" id="pub-data">{{ pub_data | replace: "</", "<\/" }}</script>

<div id="facets" class="hidden">
  <div class="facet" id="venue_tags">
    <strong>Venue</strong>
    <ul></ul>
  </div>
  <div class="facet" id="authors">
    <strong>Author</strong>
    <ul></ul>
  </div>
  <div class="facet" id="tags">
    <strong>Tag</strong>
    <ul></ul>
  </div>
  <div class="facet" id="type">
    <strong>Type</strong>
    <ul></ul>
  </div>
  <div class="facet" id="awards">
    <strong>Award</strong>
    <ul></ul>
  </div>

</div>

<div class="p1 db">
  <input id="ft-search" type="search" placeholder="Search papers..." />
</div>

<label id="only-highlight" class="hidden">
  <input type="checkbox" id="highlight">
  Show only highlights
</label>

<p id="clear-filters" class="hidden">
  <i class="fas fa-times-circle" aria-hidden="true"></i> Clear all filters. <span id="count_hidden">X</span> of <span id="count_total">X</span> publications are hidden by the filters.
</p>

{% comment %}
The filter script runs before the list is parsed so that the facets are in
place before the first paint and do not shift the list down.
{% endcomment %}
<script>
  {% include pubfilter.js %}
</script>

{% for year in pubyears %}
## {{ year.name }}
{:#y{{ year.name }} .year}
{% for pub in year.items %}
  {% include publication.html pub=pub %}
{% endfor %}
{% endfor %}
