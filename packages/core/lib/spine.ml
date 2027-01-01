(** Per-statement hash chain for the incremental evaluation cache.

    The chain has exactly one entry per [Ast.stmt]. The key at index [i] is a
    hash of the source text from its first character to the end of statement
    [i], and of the header up to the end of the `paper` line. The text counts
    as written, whitespace and comments included: a snapshot holds the spans of
    its statements, so it holds only while the text before them stays as it is.
    Appending a statement leaves all earlier keys unchanged (full prefix
    reuse); an edit changes the key of the first statement that ends after it
    and every later key. See [Session]. *)

(* All [Ast.stmt] variants carry their [Error.span] as the last field. *)
let span_of_stmt : Ast.stmt -> Error.span = function
  | Ast.Annotation a -> a.Ast.a_span
  | Ast.Mark (_, _, _, _, _, _, sp)
  | Ast.Fold (_, _, _, sp)
  | Ast.Reverse (_, _, _, sp)
  | Ast.Unfold (_, _, sp)
  | Ast.BindBundle (_, _, sp)
  | Ast.Point (_, _, sp)
  | Ast.Flip sp
  | Ast.Def (_, _, _, sp)
  | Ast.Apply (_, _, _, sp)
  | Ast.Export (_, _, sp)
  | Ast.Squash (_, _, _, _, sp)
  | Ast.Reorder (_, _, _, sp)
  | Ast.Sink (_, _, _, sp)
  | Ast.Flatten (_, _, _, _, _, sp)
  | Ast.FlattenFans (_, _, _, _, sp) -> sp

(* The unit, the shapes and the `paper` line are the program header, not
   statements, so they never appear in [prog.p_stmts]; the header seeds the
   chain instead, and the returned list stays exactly one key per Ast.stmt (keys
   align 1:1 with Session's per-statement snapshots). The end of the `paper`
   line bounds the header, because the annotations above it are the first
   statements of [prog.p_stmts]. *)
let chain_keys (src : string) (prog : Ast.program) : string list =
  (* [pos_cnum] are byte offsets into [src]; clamp defensively *)
  let offset (p : Lexing.position) = max 0 (min p.pos_cnum (String.length src)) in
  let header_stop =
    match prog.Ast.p_sheet with
    | Ast.SSquare (_, (_, stop)) | Ast.SShape (_, _, (_, stop)) -> offset stop
  in
  let hash prev text = Digest.to_hex (Digest.string (prev ^ "\x00" ^ text)) in
  let rec go prev from acc = function
    | [] -> List.rev acc
    | stmt :: rest ->
        (* an annotation above the `paper` line ends inside the header *)
        let stop = max from (offset (snd (span_of_stmt stmt))) in
        let key = hash prev (String.sub src from (stop - from)) in
        go key stop (key :: acc) rest
  in
  go (hash "header" (String.sub src 0 header_stop)) header_stop [] prog.Ast.p_stmts
