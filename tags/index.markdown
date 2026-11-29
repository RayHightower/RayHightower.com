---
layout: page
title: Blog Categories
---

<p>Feel free to choose a category that interests you.</p>

<div class="tag-cloud">
{% capture tags %}
  {% for tag in site.tags %}
    {{ tag[0] }}
  {% endfor %}
{% endcapture %}
{% assign sortedtags = tags | split:' ' | sort %}

{% for tag in sortedtags %}
  {% if tag != "" %}
    <a class="tag-cloud-item" href="/tags/{{ tag | slugify }}/">{{ tag }}</a>
  {% endif %}
{% endfor %}
</div>
