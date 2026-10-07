---
layout: content_only
permalink: /publications/
title: Publications
nav: true
nav_order: 2
---

<!-- _pages/publications.md -->

<h1 class="sr-only">{{ page.title }}</h1>

{% include publication_list_style.html %}

<div class="publications">

{% bibliography --group_by none --template about_bib %}

</div>
