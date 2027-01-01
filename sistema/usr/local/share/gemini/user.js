// Preferencias de la ventana de Gemini (no afectan al Firefox de siempre)
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.tabs.inTitlebar", 0);
user_pref("browser.startup.page", 0);
user_pref("browser.sessionstore.resume_from_crash", false);
// Sin la franja que ofrece reabrir pestañas: acá no hay menú para hacerlo
user_pref("browser.startup.couldRestoreSession.count", -1);
user_pref("browser.aboutwelcome.enabled", false);
user_pref("browser.shell.checkDefaultBrowser", false);
// Sin pestañas a la vista, cada enlace va a otra ventana para no perderlo
user_pref("browser.link.open_newwindow", 2);
user_pref("browser.link.open_newwindow.restriction", 0);
// Es un solo sitio: alcanza con pocos procesos
user_pref("dom.ipc.processCount", 1);
