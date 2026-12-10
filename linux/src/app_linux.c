/* =============================================================================
- PROJECT: King James Bible (KJV) - Linux app 1.0
- GOAL: GTK + WebKitGTK window that opens the only screen of the reader (ui/index.html), offline.
-       Structure copied from the Reina-Valera 1909 Linux app 1.0. Own id, folders and window title.
- AUTHOR: Romulo CSR (GitHub: RomuloCSR)
- BUILD: ./compilar.sh  (needs build-essential pkg-config libwebkit2gtk-4.1-dev)
- =============================================================================
 */

#define _GNU_SOURCE
#include <gtk/gtk.h>
#include <webkit2/webkit2.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <limits.h>

static GtkWidget *g_janela = NULL;
static WebKitWebView *g_web = NULL;
static char g_pasta_app[PATH_MAX];
static char g_sufixo[256] = "";      /* tests only: "?cap=43-3&tema=escuro" opens straight on that screen */
static const char *g_captura = NULL; /* tests only: KJV_CAPTURA=file.png saves a screenshot and closes */

static void pasta_do_programa(void) {
    ssize_t n = readlink("/proc/self/exe", g_pasta_app, sizeof(g_pasta_app) - 1);
    if (n <= 0) { strcpy(g_pasta_app, "."); return; }
    g_pasta_app[n] = '\0';
    char *barra = strrchr(g_pasta_app, '/');
    if (barra) *barra = '\0';
}

/* Accepts only '#' or '?' followed by letters, digits and - _ = & / . : , */
static void guardar_sufixo(const char *s) {
    if (!s || (s[0] != '#' && s[0] != '?') || strlen(s) >= sizeof(g_sufixo)) return;
    for (const char *p = s; *p; p++)
        if (!(g_ascii_isalnum(*p) || strchr("#?-_=&/.:,", *p))) return;
    strcpy(g_sufixo, s);
}

/* External links (GitHub, eBible.org and the site, in About) open in the system browser, never inside the app */
static void abrir_url(const char *uri) {
    GError *erro = NULL;
    if (!g_app_info_launch_default_for_uri(uri, NULL, &erro)) {
        if (erro) g_error_free(erro);
    }
}

static gboolean ao_decidir(WebKitWebView *w, WebKitPolicyDecision *dec, WebKitPolicyDecisionType tipo, gpointer d) {
    (void)w; (void)d;
    if (tipo == WEBKIT_POLICY_DECISION_TYPE_NAVIGATION_ACTION || tipo == WEBKIT_POLICY_DECISION_TYPE_NEW_WINDOW_ACTION) {
        WebKitNavigationAction *a = webkit_navigation_policy_decision_get_navigation_action(WEBKIT_NAVIGATION_POLICY_DECISION(dec));
        const char *uri = webkit_uri_request_get_uri(webkit_navigation_action_get_request(a));
        if (uri && (g_str_has_prefix(uri, "http://") || g_str_has_prefix(uri, "https://"))) {
            abrir_url(uri);
            webkit_policy_decision_ignore(dec);
            return TRUE;
        }
        if (uri && !g_str_has_prefix(uri, "file://") && !g_str_has_prefix(uri, "about:")) {
            webkit_policy_decision_ignore(dec);
            return TRUE;
        }
    }
    return FALSE;
}

/* ---------- Tests only: screenshot of the screen ---------- */
static void ao_capturar(GObject *obj, GAsyncResult *res, gpointer d) {
    (void)d;
    GError *erro = NULL;
    cairo_surface_t *sup = webkit_web_view_get_snapshot_finish(WEBKIT_WEB_VIEW(obj), res, &erro);
    if (sup) {
        cairo_surface_write_to_png(sup, g_captura);
        cairo_surface_destroy(sup);
        printf("CAPTURA_OK %s\n", g_captura);
    } else {
        printf("CAPTURA_FALHOU %s\n", erro ? erro->message : "");
        if (erro) g_error_free(erro);
    }
    fflush(stdout);
    gtk_widget_destroy(g_janela);
}
static gboolean capturar(gpointer d) {
    (void)d;
    webkit_web_view_get_snapshot(g_web, WEBKIT_SNAPSHOT_REGION_VISIBLE, WEBKIT_SNAPSHOT_OPTIONS_NONE, NULL, ao_capturar, NULL);
    return G_SOURCE_REMOVE;
}
static void ao_carregar(WebKitWebView *w, WebKitLoadEvent ev, gpointer d) {
    (void)w; (void)d;
    if (ev == WEBKIT_LOAD_FINISHED && g_captura) g_timeout_add(3000, capturar, NULL);
}

static void ativar(GtkApplication *app, gpointer d) {
    (void)d;
    g_janela = gtk_application_window_new(app);
    gtk_window_set_title(GTK_WINDOW(g_janela), "King James Version (KJV) · v.12/26");

    /* 960 x 860, never larger than the usable screen area; resizable */
    int larg = 960, alt = 860;
    GdkDisplay *disp = gdk_display_get_default();
    GdkMonitor *mon = disp ? gdk_display_get_primary_monitor(disp) : NULL;
    if (!mon && disp) mon = gdk_display_get_monitor(disp, 0);
    if (mon) {
        GdkRectangle area;
        gdk_monitor_get_workarea(mon, &area);
        if (alt > area.height * 92 / 100) alt = area.height * 92 / 100;
        if (larg > area.width) larg = area.width;
    }
    gtk_window_set_default_size(GTK_WINDOW(g_janela), larg, alt);
    gtk_window_set_position(GTK_WINDOW(g_janela), GTK_WIN_POS_CENTER);
    gtk_widget_set_size_request(g_janela, 360, 520);

    char icone[PATH_MAX + 64];
    snprintf(icone, sizeof(icone), "%s/bible-king-james-version-kjv.png", g_pasta_app);
    if (g_file_test(icone, G_FILE_TEST_EXISTS)) gtk_window_set_icon_from_file(GTK_WINDOW(g_janela), icone, NULL);

    /* localStorage (last chapter, text size, color and mode) saved in ~/.local/share/bible-king-james-version-kjv (only this app) */
    gchar *dados = g_build_filename(g_get_user_data_dir(), "bible-king-james-version-kjv", NULL);
    gchar *cache = g_build_filename(g_get_user_cache_dir(), "bible-king-james-version-kjv", NULL);
    g_mkdir_with_parents(dados, 0700);
    WebKitWebsiteDataManager *mgr = webkit_website_data_manager_new(
        "base-data-directory", dados, "base-cache-directory", cache, NULL);
    WebKitWebContext *ctx = webkit_web_context_new_with_website_data_manager(mgr);
    g_free(dados); g_free(cache);

    g_web = WEBKIT_WEB_VIEW(g_object_new(WEBKIT_TYPE_WEB_VIEW, "web-context", ctx, NULL));
    WebKitSettings *cfg = webkit_web_view_get_settings(g_web);
    webkit_settings_set_enable_developer_extras(cfg, FALSE);
    webkit_settings_set_enable_write_console_messages_to_stdout(cfg, FALSE);
    webkit_settings_set_javascript_can_access_clipboard(cfg, TRUE); /* Copy and Share put the text on the clipboard */
    webkit_settings_set_enable_html5_local_storage(cfg, TRUE);
    g_signal_connect(g_web, "decide-policy", G_CALLBACK(ao_decidir), NULL);
    g_signal_connect(g_web, "load-changed", G_CALLBACK(ao_carregar), NULL);

    char html_arq[PATH_MAX + 32];
    snprintf(html_arq, sizeof(html_arq), "%s/ui/index.html", g_pasta_app);
    if (!g_file_test(html_arq, G_FILE_TEST_EXISTS)) {
        GtkWidget *dlg = gtk_message_dialog_new(GTK_WINDOW(g_janela), GTK_DIALOG_MODAL, GTK_MESSAGE_ERROR,
            GTK_BUTTONS_OK, "The file ui/index.html was not found next to the program.");
        gtk_dialog_run(GTK_DIALOG(dlg));
        gtk_widget_destroy(dlg);
        g_application_quit(G_APPLICATION(app));
        return;
    }
    gchar *uri = g_filename_to_uri(html_arq, NULL, NULL);
    gchar *completo = g_strconcat(uri, g_sufixo, NULL);
    webkit_web_view_load_uri(g_web, completo);
    g_free(completo); g_free(uri);

    gtk_container_add(GTK_CONTAINER(g_janela), GTK_WIDGET(g_web));
    gtk_widget_show_all(g_janela);
}

int main(int argc, char **argv) {
    /* Software drawing: avoids black screens on computers without their own graphics card */
    g_setenv("WEBKIT_DISABLE_COMPOSITING_MODE", "1", FALSE);
    g_setenv("WEBKIT_DISABLE_DMABUF_RENDERER", "1", FALSE);
    pasta_do_programa();
    if (argc > 1) guardar_sufixo(argv[1]);
    g_captura = getenv("KJV_CAPTURA");
    GtkApplication *app = gtk_application_new("br.app.biblialivre.kingjamesversionkjv", G_APPLICATION_NON_UNIQUE);
    g_signal_connect(app, "activate", G_CALLBACK(ativar), NULL);
    int r = g_application_run(G_APPLICATION(app), 1, argv); /* arguments already handled above */
    g_object_unref(app);
    return r;
}
