import * as vscode from "vscode";
import { format } from "./format";

/** Registers the formatter. Language id, grammar and bracket/comment config
 *  are contributed declaratively by `package.json`. */
export function activate(context: vscode.ExtensionContext): void {
  context.subscriptions.push(
    vscode.languages.registerDocumentFormattingEditProvider("beloch", {
      provideDocumentFormattingEdits(document) {
        const source = document.getText();
        const formatted = format(source);
        if (formatted === null || formatted === source) return [];
        const all = new vscode.Range(document.positionAt(0), document.positionAt(source.length));
        return [vscode.TextEdit.replace(all, formatted)];
      },
    }),
  );
}

export function deactivate(): void {}
