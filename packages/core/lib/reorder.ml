(** `reorder`: a flap takes another place among the layers, and nothing
    folds. The flap is the paper that hangs on the creases of the statement:
    the parts of the paper that hold the point `moving` names, once the paper
    is cut. One crease cuts it along every hinge on its table line, several
    cut it along their own hinges alone, since the line of one may run
    through the flap. Every face stays
    where it lies, every hinge keeps its angle, and every crease stays a
    mountain or a valley. Two faces of the flap keep
    their side, and so do two faces of the rest; the layer search decides the
    side of a face of the flap and a face of the rest, under the conditions
    of every state and the (.p over .q) items. *)

let eval (ctx : Ctx.ctx) (los : Ast.line_operand list) (moving : Ast.flap_arg)
    (overs : (Ast.flap_arg * Ast.flap_arg) list) (span : Error.span) : unit =
  let st = !(ctx.Ctx.state) in
  let hs = Fold_state.hinges st in
  let cut =
    match los with
    | [ lo ] ->
        let axis = Resolve.resolve_line ctx lo in
        fun i ->
          let a, b = Fold_state.hinge_table_segment st i in
          Geom.side_of_line axis a = 0 && Geom.side_of_line axis b = 0
    | los ->
        let own =
          List.concat_map (fun lo -> snd (Resolve.hinge_segments ctx lo)) los
        in
        fun i ->
          let { Fold_state.fa; fb; _ } = hs.(i) in
          List.exists
            (fun (s : Fold_state.crease_segment) ->
              s.Fold_state.faces = (fa, fb) || s.Fold_state.faces = (fb, fa))
            own
  in
  let part = Fan_paper.parts st ~cut in
  let named =
    Resolve.anchor_faces ctx moving span
    |> List.map (fun f -> part.(f))
    |> List.sort_uniq compare
  in
  let flap = Array.map (fun k -> List.mem k named) part in
  if Array.for_all Fun.id flap then
    Error.fail ~hint:"name a crease the flap hangs on, and a point off it" span
      (match los with
      | [ _ ] -> "no crease on this line parts the flap from the rest of the paper"
      | _ -> "these creases do not part the flap from the rest of the paper");
  let fixed =
    List.map
      (fun (u, l) ->
        let i = Resolve.resolve_sector_face ctx u span
        and j = Resolve.resolve_sector_face ctx l span in
        if Fold_state.rel st i j = Fold_state.Apart then
          Error.fail ~hint:"name two faces that overlap" span
            (Printf.sprintf "%s and %s do not lie over each other"
               (Resolve.fstr u) (Resolve.fstr l));
        if flap.(i) = flap.(j) then
          Error.fail ~hint:"order a layer of the flap and a layer of the rest" span
            (Printf.sprintf "reorder keeps the order of %s and %s"
               (Resolve.fstr u) (Resolve.fstr l));
        (i, j))
      overs
  in
  let side = function Fold_state.Above -> 1 | Fold_state.Below -> -1 | Fold_state.Apart -> 0 in
  (* the faces of a folded hinge between the flap and the rest keep their
     side: exchanged, its valley would be a mountain *)
  let hinged = Hashtbl.create 8 in
  Array.iter
    (fun (h : Fold_state.hinge) ->
      let a = h.Fold_state.fa and b = h.Fold_state.fb in
      if flap.(a) <> flap.(b) && Num.sign h.Fold_state.angle <> 0 then
        Hashtbl.replace hinged (min a b, max a b) ())
    hs;
  let across i j =
    if Hashtbl.mem hinged (min i j, max i j) then
      Some (Fold_state.rel st i j = Fold_state.Above)
    else None
  in
  let states =
    match Fold_state.geometry_at_angles st ~hinges:hs ~root:0 with
    | Error v -> Error.fail span (Fold_state.violation_to_string v)
    | Ok geo -> (
        match
          Fold_state.unit_orders ~marks:(Fold_state.marks st) geo
            ~unit_of:(Array.map Bool.to_int flap)
            ~before:(fun i j -> side (Fold_state.rel st i j))
            ~turned:(Array.map (fun _ -> false) flap)
            ~across ~fixed
        with
        | Error v -> Error.fail span (Fold_state.violation_to_string v)
        | Ok l -> List.filter (fun s -> not (Fold_state.same_state s st)) l)
  in
  (match states with
  | [ s ] -> ctx.Ctx.state := s
  | [] ->
      Error.fail span
        (if overs = [] then "the flap has no other place among the layers"
         else "no place of the flap among the layers holds these items")
  | l ->
      Error.fail ~hint:"order a layer of the flap and a layer of the rest with (.p over .q)"
        span
        (Printf.sprintf "reorder is ambiguous: the flap fits %d places among the layers"
           (List.length l)));
  Ctx.push_frame ctx (Some span)
