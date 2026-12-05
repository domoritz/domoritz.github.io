---
layout: page
permalink: /projects/
title: Projects
class: projects
---

{:.hidden}
# Projects

{:.lead}
Here are some projects I have worked on for school, work, or fun. You can find the code for most of them on [GitHub](https://github.com/domoritz).

<div class="grid">
  {% for project in site.data.projects %}
    {% comment %}Load the first rows eagerly; they are likely above the fold.{% endcomment %}
    {% assign lazy = false %}{% if forloop.index > 6 %}{% assign lazy = true %}{% endif %}
    {% include project.html project=project lazy=lazy %}
  {% endfor %}
</div>
