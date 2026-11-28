---
layout: page
title: Tags
---

<p>Browse posts by topic.</p>

<ul class="tag-list">
{% capture tags %}
  {% for tag in site.tags %}
    {{ tag[0] }}
  {% endfor %}
{% endcapture %}
{% assign sortedtags = tags | split:' ' | sort %}

{% for tag in sortedtags %}
  {% if tag != "" %}
    <li>
      <a href="/tags/{{ tag | slugify }}/">{{ tag }}</a>
      <span class="tag-count">({{ site.tags[tag].size }})</span>
    </li>
  {% endif %}
{% endfor %}
</ul>
