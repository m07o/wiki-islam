/*!
 * WikiIslam Search Module
 * Client-side fuzzy search using pre-built index
 * Loads search index from /index.json
 */

(function() {
  'use strict';

  var searchIndex = [];
  var fuse = null;
  var searchInput = null;
  var resultsContainer = null;
  var isOpen = false;
  var selectedIndex = -1;

  // Initialize when DOM is ready
  document.addEventListener('DOMContentLoaded', init);

  function init() {
    // Find search inputs (desktop and mobile)
    var desktopInput = document.getElementById('wiki-search-input');
    var mobileInput = document.getElementById('wiki-mobile-search-input');

    if (desktopInput) {
      setupSearch(desktopInput, 'wiki-search-results');
    }

    if (mobileInput) {
      setupSearch(mobileInput, 'wiki-mobile-search-results');
    }

    // Load search index
    loadSearchIndex();
  }

  function setupSearch(input, resultsId) {
    var container = document.getElementById(resultsId);
    if (!container) return;

    input.addEventListener('input', debounce(handleSearch.bind(null, input, container), 150));
    input.addEventListener('focus', function() { handleSearch(input, container); });
    input.addEventListener('keydown', handleKeydown.bind(null, input, container));
    input.addEventListener('blur', function() {
      // Delay hiding to allow click on results
      setTimeout(function() { container.classList.add('hidden'); }, 200);
    });

    // Click outside to close
    document.addEventListener('click', function(e) {
      if (!input.contains(e.target) && !container.contains(e.target)) {
        container.classList.add('hidden');
      }
    });
  }

  function loadSearchIndex() {
    var script = document.currentScript || document.querySelector('script[data-search-index]');
    var indexUrl = script ? script.getAttribute('data-search-index') : '/index.json';

    if (!indexUrl) return;

    fetch(indexUrl)
      .then(function(response) { return response.json(); })
      .then(function(data) {
        searchIndex = data.filter(function(item) { return item.title && item.permalink; });
        initFuse();
      })
      .catch(function(err) {
        console.warn('Search index failed to load:', err);
      });
  }

  function initFuse() {
    if (typeof Fuse === 'undefined') {
      // Load Fuse.js dynamically if not present
      loadFuseJS().then(initFuse);
      return;
    }

    fuse = new Fuse(searchIndex, {
      keys: [
        { name: 'title', weight: 3 },
        { name: 'titleAr', weight: 2 },
        { name: 'summary', weight: 1 },
        { name: 'categories', weight: 1 },
        { name: 'tags', weight: 1 },
        { name: 'content', weight: 0.5 }
      ],
      threshold: 0.4,
      includeScore: true,
      includeMatches: true,
      minMatchCharLength: 2,
      ignoreLocation: true,
      findAllMatches: true
    });
  }

  function loadFuseJS() {
    return new Promise(function(resolve, reject) {
      var script = document.createElement('script');
      script.src = 'https://cdn.jsdelivr.net/npm/fuse.js@7.0.0/dist/fuse.min.js';
      script.onload = resolve;
      script.onerror = reject;
      document.head.appendChild(script);
    });
  }

  function handleSearch(input, container) {
    var query = input.value.trim();

    if (!query || query.length < 2) {
      container.classList.add('hidden');
      container.innerHTML = '';
      return;
    }

    if (!fuse) {
      container.innerHTML = '<div class="px-4 py-2 text-sm text-gray-500 dark:text-gray-400">Loading search...</div>';
      container.classList.remove('hidden');
      return;
    }

    var results = fuse.search(query).slice(0, 8);
    renderResults(results, container, query);
    container.classList.remove('hidden');
    selectedIndex = -1;
  }

  function renderResults(results, container, query) {
    if (results.length === 0) {
      container.innerHTML = '<div class="px-4 py-2 text-sm text-gray-500 dark:text-gray-400">No results found</div>';
      return;
    }

    var html = results.map(function(result, index) {
      var item = result.item;
      var title = highlightMatch(item.title, query);
      var titleAr = item.titleAr ? highlightMatch(item.titleAr, query) : '';
      var category = item.categories && item.categories.length ? item.categories[0] : '';

      return (
        '<a href="' + item.permalink + '" class="wiki-search-result-item" data-index="' + index + '">' +
          '<div class="wiki-search-result-title">' + title + '</div>' +
          (titleAr ? '<div class="wiki-search-result-title-ar" dir="rtl">' + titleAr + '</div>' : '') +
          (category ? '<div class="wiki-search-result-category text-xs text-gray-500 dark:text-gray-400">' + category + '</div>' : '') +
        '</a>'
      );
    }).join('');

    container.innerHTML = html;

    // Add click handlers
    container.querySelectorAll('.wiki-search-result-item').forEach(function(el) {
      el.addEventListener('click', function(e) {
        e.preventDefault();
        window.location.href = this.href;
      });
    });
  }

  function highlightMatch(text, query) {
    if (!text) return '';
    var regex = new RegExp('(' + escapeRegExp(query) + ')', 'gi');
    return text.replace(regex, '<mark class="bg-yellow-200 dark:bg-yellow-800">$1</mark>');
  }

  function escapeRegExp(string) {
    return string.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  function handleKeydown(input, container, e) {
    var items = container.querySelectorAll('.wiki-search-result-item');
    if (items.length === 0) return;

    switch (e.key) {
      case 'ArrowDown':
        e.preventDefault();
        selectedIndex = Math.min(selectedIndex + 1, items.length - 1);
        updateSelection(items);
        break;
      case 'ArrowUp':
        e.preventDefault();
        selectedIndex = Math.max(selectedIndex - 1, 0);
        updateSelection(items);
        break;
      case 'Enter':
        e.preventDefault();
        if (selectedIndex >= 0 && items[selectedIndex]) {
          items[selectedIndex].click();
        }
        break;
      case 'Escape':
        container.classList.add('hidden');
        input.blur();
        break;
    }
  }

  function updateSelection(items) {
    items.forEach(function(item, index) {
      if (index === selectedIndex) {
        item.classList.add('bg-gray-100', 'dark:bg-gray-700');
        item.scrollIntoView({ block: 'nearest' });
      } else {
        item.classList.remove('bg-gray-100', 'dark:bg-gray-700');
      }
    });
  }

  function debounce(func, wait) {
    var timeout;
    return function() {
      var context = this, args = arguments;
      clearTimeout(timeout);
      timeout = setTimeout(function() { func.apply(context, args); }, wait);
    };
  }

  // Expose for debugging
  window.WikiSearch = {
    reindex: loadSearchIndex
  };
})();