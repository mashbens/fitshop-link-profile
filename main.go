// FitShop link-in-bio: satu halaman (lokasi, WA admin, testimoni) tanpa dependency.
// Isi halaman ada di content.json (ikut ter-embed ke binary saat build).
package main

import (
	"bytes"
	"embed"
	"encoding/json"
	"flag"
	"html/template"
	"io/fs"
	"log"
	"net/http"
	"net/url"
	"os"
	"strings"
	"time"
)

//go:embed web/index.html
var indexHTML string

//go:embed web/static
var staticFS embed.FS

//go:embed content.json
var defaultContent []byte

type Link struct {
	Title    string `json:"title"`
	Subtitle string `json:"subtitle"`
	MapsURL  string `json:"maps_url,omitempty"`
	Number   string `json:"number,omitempty"`
	Message  string `json:"message,omitempty"`
}

type Testimonial struct {
	Name   string `json:"name"`
	City   string `json:"city"`
	Rating int    `json:"rating"`
	Text   string `json:"text"`
}

type Content struct {
	Name         string `json:"name"`
	Tagline      string `json:"tagline"`
	Badge        string `json:"badge"`
	SiteURL      string `json:"site_url"`
	Location     Link   `json:"location"`
	WhatsApp     Link   `json:"whatsapp"`
	Testimonials struct {
		Title    string        `json:"title"`
		Subtitle string        `json:"subtitle"`
		Items    []Testimonial `json:"items"`
	} `json:"testimonials"`
}

func (c Content) WhatsAppURL() string {
	n := strings.TrimLeft(strings.NewReplacer(" ", "", "-", "", "+", "").Replace(c.WhatsApp.Number), "0")
	u := "https://wa.me/" + n
	if c.WhatsApp.Message != "" {
		u += "?text=" + url.PathEscape(c.WhatsApp.Message)
	}
	return u
}

func (c Content) Initial() string { return first(c.Name) }

func first(s string) string {
	r := []rune(strings.TrimSpace(s))
	if len(r) == 0 {
		return "?"
	}
	return strings.ToUpper(string(r[0]))
}

func stars(n int) []bool {
	s := make([]bool, 5)
	for i := range s {
		s[i] = i < n
	}
	return s
}

func main() {
	health := flag.Bool("health", false, "cek /healthz lalu keluar (dipakai HEALTHCHECK Docker)")
	flag.Parse()

	port := env("PORT", "8080")
	if *health {
		resp, err := http.Get("http://127.0.0.1:" + port + "/healthz")
		if err != nil || resp.StatusCode != http.StatusOK {
			os.Exit(1)
		}
		os.Exit(0)
	}

	raw := defaultContent
	if p := os.Getenv("CONTENT_FILE"); p != "" { // opsional: override tanpa rebuild
		b, err := os.ReadFile(p)
		if err != nil {
			log.Fatalf("baca %s: %v", p, err)
		}
		raw = b
	}
	var c Content
	if err := json.Unmarshal(raw, &c); err != nil {
		log.Fatalf("content.json tidak valid: %v", err)
	}

	tpl := template.Must(template.New("index").Funcs(template.FuncMap{"stars": stars, "first": first}).Parse(indexHTML))
	var page bytes.Buffer
	if err := tpl.Execute(&page, c); err != nil {
		log.Fatalf("render: %v", err)
	}
	pageBytes := page.Bytes()
	started := time.Now()

	static, _ := fs.Sub(staticFS, "web/static")
	mux := http.NewServeMux()
	mux.Handle("/static/", cache(http.StripPrefix("/static/", http.FileServerFS(static))))
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, _ *http.Request) { w.Write([]byte("ok")) })
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		if r.URL.Path != "/" && r.URL.Path != "/index.html" {
			http.Redirect(w, r, "./", http.StatusFound)
			return
		}
		w.Header().Set("Content-Type", "text/html; charset=utf-8")
		w.Header().Set("Cache-Control", "no-cache")
		http.ServeContent(w, r, "index.html", started, bytes.NewReader(pageBytes))
	})

	srv := &http.Server{
		Addr:              ":" + port,
		Handler:           secure(mux),
		ReadHeaderTimeout: 5 * time.Second,
		WriteTimeout:      10 * time.Second,
		IdleTimeout:       60 * time.Second,
	}
	log.Printf("FitShop linktree jalan di http://localhost:%s", port)
	log.Fatal(srv.ListenAndServe())
}

func cache(h http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Cache-Control", "public, max-age=86400")
		h.ServeHTTP(w, r)
	})
}

func secure(h http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("X-Content-Type-Options", "nosniff")
		w.Header().Set("Referrer-Policy", "strict-origin-when-cross-origin")
		w.Header().Set("X-Frame-Options", "DENY")
		h.ServeHTTP(w, r)
	})
}

func env(k, d string) string {
	if v := os.Getenv(k); v != "" {
		return v
	}
	return d
}
