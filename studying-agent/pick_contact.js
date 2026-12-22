// usage: osascript -l JavaScript pick_contact.js      prints the chosen phone number, or nothing if cancelled.
// Reads names and numbers from the Contacts app (macOS asks for permission) and shows them in a list. Nothing is stored or sent.
function rows(names, phones) { // -> ["Name   +420 ..."] sorted by name, one row per number
  const out = [];
  names.forEach((n, i) => (phones[i] || []).forEach(p => { if (p) out.push((n || "(no name)") + SEP + p); }));
  return out.sort((a, b) => a.localeCompare(b));
}
const SEP = "   ";
function run() {
  const people = Application("Contacts").people;
  const list = rows(people.name(), people.phones.value());
  const app = Application.currentApplication();
  app.includeStandardAdditions = true;
  if (!list.length) { app.displayDialog("There are no phone numbers in Contacts.", { buttons: ["OK"], defaultButton: "OK" }); return ""; }
  const r = app.chooseFromList(list, { withTitle: "Study Agent", withPrompt: "Who should receive the answers by iMessage? Type the first letters to jump to a name.", okButtonName: "Choose" });
  return r ? r[0].slice(r[0].lastIndexOf(SEP) + SEP.length) : "";
}
