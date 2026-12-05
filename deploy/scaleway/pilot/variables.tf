# --- Grundlagen -------------------------------------------------------------

variable "project_id" {
  description = "ID des Projekts ajm-pilot (Ausgabe von bootstrap)"
  type        = string
}

variable "region" {
  description = "Scaleway-Region"
  type        = string
  default     = "fr-par"
}

variable "prefix" {
  description = "Präfix für alle Ressourcennamen"
  type        = string
  default     = "ajm-pilot"
}

variable "state_passphrase" {
  description = "Passphrase für die State-Verschlüsselung (min. 16 Zeichen)"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.state_passphrase) >= 16
    error_message = "Die Passphrase muss mindestens 16 Zeichen lang sein."
  }
}

variable "operator_principal" {
  description = <<-EOT
    Wer OpenTofu ausführt, im Format der Bucket-Policy, z. B.
    "user_id:<uuid>" oder "application_id:<uuid>". Ohne diesen Eintrag
    sperrt die Bucket-Policy dich selbst aus dem Dokumenten-Bucket aus.
  EOT
  type        = string
}

# --- Domains ----------------------------------------------------------------

variable "base_domain" {
  description = "Basisdomain, z. B. ajm.example"
  type        = string
}

variable "app_subdomain" {
  description = "Subdomain der Anwendung. Leer: die App läuft auf der Basisdomain selbst (dann ALIAS statt CNAME)"
  type        = string
  default     = "app"
}

variable "enable_id_domain" {
  description = "Erst true, wenn der CNAME id.<domain> gesetzt ist (Output dns_id)"
  type        = bool
  default     = false
}

variable "enable_app_domain" {
  description = "Erst true, wenn der Eintrag aus dem Output dns_app gesetzt ist"
  type        = bool
  default     = false
}

# --- Images -----------------------------------------------------------------

variable "app_image" {
  description = "AJM-Pilot-Image in der Scaleway-Registry, mit festem Tag"
  type        = string
}

variable "gotenberg_image" {
  description = "Gotenberg-Image, in die eigene Registry gespiegelt"
  type        = string
  default     = "rg.fr-par.scw.cloud/ajm-pilot/gotenberg:8"
}

variable "pocketid_image" {
  description = "Pocket-ID-Image, in die eigene Registry gespiegelt"
  type        = string
  default     = "rg.fr-par.scw.cloud/ajm-pilot/pocket-id:v1"
}

# --- Anwendung ----------------------------------------------------------------

variable "llm_model" {
  description = "Modellname bei Scaleway Generative APIs"
  type        = string
  default     = "mistral-small-3.2-24b-instruct-2506"
}

variable "llm_max_output_tokens" {
  description = <<-EOT
    Obergrenze für die Antwort des Modells beim Einlesen einer Anzeige (LLM_MAX_OUTPUT_TOKENS).
    Der Standard der App ist 300 und schneidet längere Antworten ab ("cut off at 300 tokens").
  EOT
  type        = number
  default     = 1500
}

variable "cv_matching_model" {
  description = <<-EOT
    Modell nur für den CV-Abgleich bei Scaleway Generative APIs. Leer = wie llm_model.
    Das Einlesen von Anzeigen bleibt beim kleineren llm_model.
  EOT
  type        = string
  default     = ""
}

variable "legal_operator" {
  description = <<-EOT
    Betreiber*in, wie Impressum und Datenschutzerklärung sie nennen. Leer zeigen beide
    Seiten "nicht hinterlegt". Die echten Werte gehören in pilot.tfvars, nicht ins Repo.
  EOT
  type = object({
    name    = optional(string, "")
    email   = optional(string, "")
    address = optional(string, "")
  })
  default = {}
}

variable "gotenberg_min_scale" {
  description = <<-EOT
    Wie viele Gotenberg-Instanzen immer warm laufen. 0 = Scale-to-Zero (günstig, aber jeder
    Import startet kalt und zwei gleichzeitige Renderings können sich eine Instanz teilen).
    2 hält zwei warme Instanzen bereit und kostet Dauerbetrieb.
  EOT
  type        = number
  default     = 0
}

variable "legal_dir" {
  description = <<-EOT
    Ordner mit <slug>.<lang>.yaml (Impressum, Datenschutz), z. B. der Checkout eines privaten
    Repos. Leer = die App zeigt die Texte aus dem Image, die den Betreiber nicht nennen.
  EOT
  type        = string
  default     = ""
}

variable "app_min_scale" {
  description = "0 = Scale-to-Zero; 1 = immer warm"
  type        = number
  default     = 0
}

# --- Geheimnisse (nie in Dateien, nur per TF_VAR_...) -------------------------

variable "sse_c_key" {
  description = "AES-256-Schlüssel für SSE-C, Base64 (openssl rand -base64 32)"
  type        = string
  sensitive   = true
}

variable "pocketid_encryption_key" {
  description = "ENCRYPTION_KEY für Pocket ID (openssl rand -base64 32)"
  type        = string
  sensitive   = true
}

variable "oidc_client_id" {
  description = "Client-ID aus der Pocket-ID-Oberfläche (Phase 2)"
  type        = string
  default     = ""
}

variable "oidc_client_secret" {
  description = "Client-Secret aus der Pocket-ID-Oberfläche (Phase 2)"
  type        = string
  sensitive   = true
  default     = ""
}
