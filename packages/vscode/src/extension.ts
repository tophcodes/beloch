import * as vscode from "vscode";
import { format } from "./format";
import { lint } from "./lint";

/** Marks a diagnostic whose span the quick fix removes. */
const REMOVABLE = "redundant-item";

/** Registers the formatter, the linter and its quick fix. Language id, grammar
 *  and bracket/comment config are contributed declaratively by `package.json`. */
export function activate(context: vscode.ExtensionContext): void {
  const diagnostics = vscode.languages.createDiagnosticCollection("beloch");
  const update = (document: vscode.TextDocument) => {
    if (document.languageId === "beloch") diagnostics.set(document.uri, diagnose(document));
  };
  vscode.workspace.textDocuments.forEach(update);
  context.subscriptions.push(
    diagnostics,
    vscode.workspace.onDidOpenTextDocument(update),
    vscode.workspace.onDidChangeTextDocument((e) => update(e.document)),
    vscode.workspace.onDidCloseTextDocument((d) => diagnostics.delete(d.uri)),
    vscode.languages.registerDocumentFormattingEditProvider("beloch", {
      provideDocumentFormattingEdits(document) {
        const source = document.getText();
        const formatted = format(source);
        if (formatted === null || formatted === source) return [];
        const all = new vscode.Range(document.positionAt(0), document.positionAt(source.length));
        return [vscode.TextEdit.replace(all, formatted)];
      },
    }),
    vscode.languages.registerCodeActionsProvider(
      "beloch",
      { provideCodeActions: (document, _range, { diagnostics }) => diagnostics.filter((d) => d.code === REMOVABLE).map((d) => removal(document, d)) },
      { providedCodeActionKinds: [vscode.CodeActionKind.QuickFix] },
    ),
  );
}

function diagnose(document: vscode.TextDocument): vscode.Diagnostic[] {
  return lint(document.getText()).map((f) => {
    const range = new vscode.Range(document.positionAt(f.start), document.positionAt(f.end));
    const d = new vscode.Diagnostic(range, `${f.message}\n${f.hint}`, vscode.DiagnosticSeverity.Information);
    d.source = "beloch";
    if (f.removable) {
      d.code = REMOVABLE;
      d.tags = [vscode.DiagnosticTag.Unnecessary];
    }
    return d;
  });
}

/** Deletes the item together with the whitespace before it. */
function removal(document: vscode.TextDocument, diagnostic: vscode.Diagnostic): vscode.CodeAction {
  const start = document.offsetAt(diagnostic.range.start);
  const before = document.getText().slice(0, start).trimEnd().length;
  // A comment before the item runs to the end of its line, so that break stays.
  const commented = document.lineAt(document.positionAt(before)).text.includes(";");
  const range = new vscode.Range(commented ? diagnostic.range.start : document.positionAt(before), diagnostic.range.end);
  const action = new vscode.CodeAction(`Remove ${document.getText(diagnostic.range)}`, vscode.CodeActionKind.QuickFix);
  action.edit = new vscode.WorkspaceEdit();
  action.edit.delete(document.uri, range);
  action.diagnostics = [diagnostic];
  action.isPreferred = true;
  return action;
}

export function deactivate(): void {}
