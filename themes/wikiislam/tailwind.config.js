/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "../../layouts/**/*.html",
    "../../layouts/partials/**/*.html",
    "../assets/js/**/*.js",
  ],
  darkMode: "selector", // Use [data-theme="dark"] on <html>
  theme: {
    extend: {
      colors: {
        // WikiIslam Color Palette
        wiki: {
          // Primary Emerald/Green
          primary: {
            50: "#ecfdf5",
            100: "#d1fae5",
            200: "#a7f3d0",
            300: "#6ee7b7",
            400: "#34d399",
            500: "#10b981",
            600: "#059669",
            700: "#047857",
            800: "#065f46",
            900: "#064e3b",
            950: "#022c22",
          },
          // Wikipedia Blue for links
          blue: {
            light: "#0645ad",
            dark: "#6b9eff",
          },
          // Neutral grays
          gray: {
            50: "#f9fafb",
            100: "#f3f4f6",
            200: "#e5e7eb",
            300: "#d1d5db",
            400: "#9ca3af",
            500: "#6b7280",
            600: "#4b5563",
            700: "#374151",
            800: "#1f2937",
            900: "#111827",
            950: "#030712",
          },
          // Surface colors
          surface: {
            light: "#ffffff",
            dark: "#111827",
            hoverLight: "#f3f4f6",
            hoverDark: "#1f2937",
          },
          // Border colors
          border: {
            light: "#e5e7eb",
            dark: "#374151",
          },
          // Infobox background
          infobox: {
            light: "#f8f9fa",
            dark: "#1f2937",
          },
          // TOC background
          toc: {
            light: "#f8f9fa",
            dark: "#1f2937",
          },
        },
      },
      fontFamily: {
        // Latin fonts - system font stack with Georgia/serif for Wikipedia feel
        sans: [
          "system-ui",
          "-apple-system",
          "BlinkMacSystemFont",
          "Segoe UI",
          "Roboto",
          "Helvetica Neue",
          "Arial",
          "sans-serif",
        ],
        serif: [
          "Linux Libertine",
          "Georgia",
          "Cambria",
          "Times New Roman",
          "Times",
          "serif",
        ],
        // Arabic font - loaded via Google Fonts
        arabic: [
          "Amiri",
          "Traditional Arabic",
          "Noto Naskh Arabic",
          "Scheherazade New",
          "serif",
        ],
      },
      fontSize: {
        // Wikipedia-style scale
        "wiki-xs": ["0.75rem", { lineHeight: "1.5" }],
        "wiki-sm": ["0.875rem", { lineHeight: "1.5" }],
        "wiki-base": ["1rem", { lineHeight: "1.7" }],
        "wiki-lg": ["1.125rem", { lineHeight: "1.7" }],
        "wiki-xl": ["1.25rem", { lineHeight: "1.6" }],
        "wiki-2xl": ["1.5rem", { lineHeight: "1.5" }],
        "wiki-3xl": ["1.875rem", { lineHeight: "1.4" }],
        "wiki-4xl": ["2.25rem", { lineHeight: "1.3" }],
        "wiki-5xl": ["3rem", { lineHeight: "1.2" }],
      },
      spacing: {
        // Custom spacing for wiki layout
        "wiki-content": "720px",  // Max content width
        "wiki-sidebar": "240px",  // TOC sidebar width
        "wiki-gap": "40px",       // Gap between content and sidebar
      },
      maxWidth: {
        "wiki-prose": "720px",
        "wiki-wide": "980px",
      },
      boxShadow: {
        "wiki-sm": "0 1px 2px 0 rgb(0 0 0 / 0.05)",
        "wiki-md": "0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1)",
        "wiki-lg": "0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1)",
        "wiki-infobox": "0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1)",
      },
      borderWidth: {
        "wiki": "1px",
      },
      borderColor: {
        "wiki-light": "#a2a9b1",
        "wiki-dark": "#3a3f47",
      },
      transitionDuration: {
        "wiki-fast": "150ms",
        "wiki-normal": "200ms",
      },
      transitionTimingFunction: {
        "wiki-smooth": "cubic-bezier(0.4, 0, 0.2, 1)",
      },
    },
  },
  plugins: [],
}