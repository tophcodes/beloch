(** The disposition verbs that write to the fold state: `mark`, `fold`,
    `unfold` and `reverse` (spec folded-state, "Only a verb changes the
    state"). Every stateful function takes [(ctx : Ctx.ctx)] as its first
    parameter. *)

open Ctx

let tear_error span (ta, tb) =
  let ta = Scale.point ta and tb = Scale.point tb in
  Error.fail
    ~hint:"move those layers too, or fold along a crease on the axis" span
    (Printf.sprintf
       "the moving flap is joined to a stationary layer along a segment \
        ((%g,%g)-(%g,%g)) that is not on the fold axis — it cannot fold on \
        its own without tearing the paper"
       (Num.to_float ta.Geom.x) (Num.to_float ta.Geom.y)
       (Num.to_float tb.Geom.x) (Num.to_float tb.Geom.y))

let run_fold (ctx : Ctx.ctx) ~(span : Error.span) ~(axis : Geom.line)
    ~(fs : Ast.fold_spec) ~(implied : Ast.point_operand option)
    ~(side_override : int option) ~(crease_id : int)
    ~(prov : State.provenance option) : unit =
  (* With all of the paper on one side of the line (along the edge of the
     paper, through a single corner, or along hinges with every layer on one
     side) a fold would reflect every layer and open or close nothing, so it
     is an error; turning some layers over such a line is `unfold`
     (spec folds, "fold refuses a line with all of the paper on one side").
     A line along hinges with paper on both sides folds: the
     hinges on it toggle (`lem-toggle`). *)
  if not (Fold_state.paper_on_both_sides !(ctx.state) axis) then
    Error.fail
      ~hint:"unfold (…) (moving .p) turns the layers of .p over the line"
      span
      "every layer lies on one side of this line, so it does not separate the \
       paper into two flaps and a fold along it has nothing to fold over; to \
       turn layers over it about the hinges on it, write unfold";
  (* [side_override] fixes the moving side (axiom-5 derived direction), so the
     anchor is only needed to scope an `up to` range *)
  let anchor_arg =
    match (fs.Ast.moving, implied) with
    | Some fa, _ -> Some fa
    | None, Some p -> Some (Ast.FlapPoint p)
    | None, None -> None
  in
  let valley = fs.Ast.direction = Ast.Valley in
  let record ~move_side moving placement =
    Ctx.record_write ctx
      (Trace.fold_terms !(ctx.state) ~axis ~move_side ~moving placement)
      []
  in
  let outside = if valley then Fold_state.Top else Fold_state.Bottom in
  (* The moving side comes from the side items, else from the anchor; the
     anchor names a side and nothing else (spec folds,
     "The anchor of a fold names its side and nothing more"). *)
  let move_side () =
    match (side_override, anchor_arg) with
    | Some s, _ -> s
    | None, Some fa -> Resolve.default_move_side ctx axis fa span
    | None, None -> Error.fail span "this fold needs `moving .p` to choose the side"
  in
  let apply ~move_side moving_parents =
    record ~move_side moving_parents outside;
    (match
       Fold_state.scoped_fold_hinge_closed !(ctx.state) ~axis ~move_side
         ~moving_parents
     with
    | Ok () -> ()
    | Error t -> tear_error span t);
    ctx.state :=
      Axis_fan.fold !(ctx.state) ~moving_parents ~axis ~move_side ~valley
        ~crease_id ~prov
  in
  match (fs.Ast.place, fs.Ast.up_to) with
  | Some place, depth ->
      (* A placed fold: every layer on the moving side, or with `up to` the
         flap it names, moves as one block and is spliced next to the target
         flap instead of at the outside of the stack. The direction follows
         from the placement, so [valley] is unused here. *)
      if anchor_arg = None && side_override = None then
        Error.fail span "a placed fold needs `moving .p` or `staying .q` to name the side";
      let move_side, block, placement =
        Resolve.placed_fold_plan ctx axis ~anchor:anchor_arg ~depth ?side:side_override
          ~place span
      in
      record ~move_side block placement;
      (match
         Fold_state.scoped_fold_hinge_closed !(ctx.state) ~axis ~move_side
           ~moving_parents:block
       with
      | Ok () -> ()
      | Error t -> tear_error span t);
      (match
         Axis_fan.fold_blocks ~crease_id ~blocks:[ (block, placement) ]
           !(ctx.state) ~axis ~move_side ~prov
       with
      | Ok st -> ctx.state := st
      | Error v ->
          Error.fail span
            (Resolve.placement_failure_message (fst place) (snd place) v))
  | None, None ->
      (* every layer on the moving side *)
      let move_side = move_side () in
      let seed = List.init (Array.length (Fold_state.faces !(ctx.state))) Fun.id in
      apply ~move_side
        (Fold_state.default_scope !(ctx.state) ~axis ~move_side ~valley ~seed)
  | None, Some tgt -> (
      (* the layers from the flap `up to` names outward *)
      let move_side = move_side () in
      let target = Resolve.target_of ctx tgt span in
      (* the anchor is where a walk to a crease target starts, and nothing
         else: a face carrying it with a piece on the moving side *)
      let anchor =
        match (target, anchor_arg) with
        | Fold_state.TargetHinged _, Some fa ->
            let st = !(ctx.state) in
            let faces = Resolve.anchor_faces ctx fa span in
            Some
              (match
                 List.find_opt
                   (fun f ->
                     Array.length
                       (Geom.clip_convex_halfplane axis move_side
                          (Fold_state.table_polygon st f))
                     >= 3)
                   faces
               with
              | Some f -> f
              | None -> List.hd faces)
        | _ -> None
      in
      match
        Fold_state.select_scope !(ctx.state) ~axis ~move_side ~valley ~anchor
          ~target
      with
      | Error (msg, hint) -> Error.fail ?hint span msg
      | Ok moving_parents -> apply ~move_side moving_parents)

(* ---- the output clause (BELOCH-WRITES.md) ---- *)

(* The crease id a write scores under, the check its axis has to pass before
   the write runs, and the binding step to run once the write has succeeded.
   [Anonymous] and [Named _] score a crease of their own, so they take
   [fresh ()]; `into` scores onto the crease its name is already bound to, so
   a fold along a mark keeps one id instead of minting a second, coincident
   crease for the emitter to supersede. *)
let crease_id_for (ctx : Ctx.ctx) (out : Ast.output) ~(fresh : unit -> int) :
    int * (Geom.line -> unit) * (crease_val -> unit) =
  match out with
  | Ast.Anonymous -> (fresh (), ignore, fun _ -> ())
  | Ast.Named (n, rebind, sp) -> (fresh (), ignore, bind_output ctx n ~rebind sp)
  | Ast.Into (n, sp) ->
      let cid, check_axis = Resolve.into_crease ctx n sp in
      (* a fold promotes the mark it scored into to material; a mark adds a
         record under the id already bound and changes nothing *)
      ( cid, check_axis,
        fun cv ->
          match cv with
          | Material _ -> promote_crease ctx n cv
          | Mark _ | Bundle _ | Edge _ -> () )

(* Resolve a [markable] to either a fresh construction (axis, [provenance], the
   side that folds over where the side items fix it, and the implied anchor)
   or an existing line to fold or mark along. [fold] is true for the writes
   that move paper, which need a side the fold can take. *)
let resolve_markable (ctx : Ctx.ctx) (span : Error.span) (out : Ast.output)
    ~(fold : bool) (sides : Ast.sides) (m : Ast.markable) =
  match m with
  | Ast.MConstruction c ->
      let cid, check_axis, bind_out =
        crease_id_for ctx out ~fresh:Fold_state.fresh_crease_id
      in
      let prov_name =
        match out with
        | (Ast.Named (n, _, _) | Ast.Into (n, _)) when not (is_temp n) -> (
            match ctx.name_ctx with
            | Root -> Some n
            | InInstance i -> Some (i ^ "." ^ n)
            | Anon -> None)
        | _ -> None
      in
      let cl, pending = Axiom.axis_of ctx span c in
      let { Axiom.line = axis; fold_side = side_override; sources } =
        Axiom.select ctx span pending ~fold sides
      in
      let axiom = Axiom.tag cl in
      let prov : State.provenance option =
        Some { State.axiom; sources; span; name = prov_name; stmt = Ctx.stmt_index ctx }
      in
      check_axis axis;
      (* the implied anchor seeds the moving flap only where it lies on the
         side that folds over; an alignment met by the other object leaves it
         behind *)
      let implied =
        match (Axiom.implied_point cl, side_override) with
        | Some po, Some s when Geom.side_of_line axis (Resolve.table_of ctx po) <> s -> None
        | ip, _ -> ip
      in
      `Fresh (cid, bind_out, axis, prov, side_override, implied)
  | Ast.MLine lo -> `Existing lo

let eval_mark (ctx : Ctx.ctx) (out : Ast.output) (m : Ast.markable)
    (ext : Ast.extent) (dir : Ast.direction) (layer_opt : Ast.flap_arg option)
    (sides : Ast.sides) (span : Error.span) : unit =
  let intent = intent_of dir in
  (* a `mark` along an already-bound crease records a material chord of its
     own *)
  let cid, bind_out, table_axis, prov =
    match resolve_markable ctx span out ~fold:false sides m with
    | `Fresh (cid, bind_out, axis, prov, _side_override, _implied) ->
        (cid, bind_out, axis, prov)
    | `Existing lo ->
        if sides.Ast.s_staying <> None || sides.Ast.s_moving <> None then
          Error.fail ~hint:"drop them" span
            "a mark along an existing line has no candidates to select and moves \
             nothing, so it takes no staying or moving";
        let axis = Resolve.resolve_line ctx lo in
        let cid, check_axis, bind_out =
          crease_id_for ctx out ~fresh:Fold_state.fresh_crease_id
        in
        check_axis axis;
        (cid, bind_out, axis, None)
  in
  (* One mark per piece, all under [cid]: a piece per layer the mark scores.
     The statement's own entry carries the first piece; every piece stays
     kept. *)
  let record_pieces pieces =
    let ms =
      List.map
        (fun (mgeom, paper_axis) ->
          { Fold_state.mgeom; mline = paper_axis; mintent = intent;
            mcrease_id = cid; mprov = prov })
        pieces
    in
    List.iter (fun m -> ctx.state := Fold_state.add_mark !(ctx.state) m) ms;
    (* a piece on a hinge that cuts no face changes nothing in this state or
       any later one: remember it so that the frames skip its test *)
    let st = !(ctx.state) in
    let absorbed =
      List.filter
        (fun (m : Fold_state.mark) ->
          match m.Fold_state.mgeom with
          | Fold_state.MSeg (a, b) ->
              Fold_state.mark_graduates st m
              && not (Fold_state.paper_segment_cuts_a_face st (a, b))
          | Fold_state.MPoint _ -> false)
        ms
    in
    if absorbed <> [] then
      Hashtbl.replace ctx.absorbed cid
        (absorbed @ Option.value ~default:[] (Hashtbl.find_opt ctx.absorbed cid));
    let prior_kept =
      match ctx.statements_rev with
      | prev :: _ -> prev.sl_kept
      | [] -> []
    in
    let first = List.hd ms in
    ctx.statements_rev <-
      { sl_kind = SMark; sl_span = span;
        sl_frame_index = List.length ctx.frames_rev; sl_mark = Some first;
        sl_kept = prior_kept @ ms; sl_parent = ctx.parent }
      :: ctx.statements_rev;
    bind_out (Mark (cid, first.Fold_state.mline))
  in
  let record mgeom paper_axis = record_pieces [ (mgeom, paper_axis) ] in
  (* A full mark is the whole line clipped to each flap it scores; each
     piece records as a material chord (never subdivides) between the
     extreme endpoints of that flap's per-face paper clips. With `on` it
     scores the named flap; without, every flap the line crosses, one piece
     per flap (spec folds,
     "A mark without on scores every layer its line crosses"). *)
  let record_full () =
    let st = !(ctx.state) in
    let n = Array.length (Fold_state.faces st) in
    let chord_of flap =
      List.filter_map
        (fun fi -> Fold_state.axis_chord_in_face st fi table_axis)
        flap
      |> List.concat_map (fun (p, q) -> [ p; q ])
      |> Geom.extreme_pair
    in
    let piece (a, b) = (Fold_state.MSeg (a, b), Geom.line_through a b) in
    match layer_opt with
    | Some _ -> (
        let clips =
          List.init n Fun.id
          |> List.filter_map (fun fi -> Fold_state.axis_chord_in_face st fi table_axis)
        in
        let rep =
          match clips with
          | (p, q) :: _ ->
              { Geom.x = Num.div (Num.add p.Geom.x q.Geom.x) (Num.of_int 2);
                y = Num.div (Num.add p.Geom.y q.Geom.y) (Num.of_int 2) }
          | [] -> Error.fail span "the mark's line does not cross the paper"
        in
        let flap = Resolve.resolve_mark_flap ctx layer_opt rep span in
        match chord_of flap with
        | Some ab -> record_pieces [ piece ab ]
        | None -> Error.fail span "the mark's line does not cross its flap")
    | None -> (
        let cl = Fold_state.coplanar_clusters st in
        let flaps =
          List.sort_uniq compare (List.init n (fun fi -> cl.(fi)))
          |> List.map (fun id -> List.filter (fun fi -> cl.(fi) = id) (List.init n Fun.id))
        in
        match List.filter_map chord_of flaps with
        | [] -> Error.fail span "the mark's line does not cross the paper"
        | chords -> record_pieces (List.map piece chords))
  in
  (* Behavior 4: dispatch a partial extent's classification. Under the
     material-layer model NO mark subdivides: [CSubdivide] (a full chord
     between two boundary points) records exactly like [CRecord]. Only
     `Ast.Between` can ever yield [CCrossesFold]. *)
  let dispatch_partial ~flap ~extent_geom ~paper_axis =
    match
      Fold_state.classify_mark_extent !(ctx.state) ~flap ~axis:paper_axis
        ~extent_geom
    with
    | Fold_state.CSubdivide (a, b) -> record (Fold_state.MSeg (a, b)) paper_axis
    | Fold_state.CRecord g -> record g paper_axis
    | Fold_state.CCrossesFold _ ->
        let a, b =
          match ext with Ast.Between (a, b) -> (a, b) | _ -> assert false
        in
        Error.fail span
          (Printf.sprintf
             "the mark's extent from %s to %s crosses a folded crease \
              (it leaves its flap)"
             (Resolve.pstr a) (Resolve.pstr b))
  in
  (* A partial extent without `on`: a piece on every flap under the extent,
     its material of the axis clipped to the extent (spec folds,
     "A mark without on scores every layer its line crosses"). *)
  let record_partial_every_layer extent_geom =
    let st = !(ctx.state) in
    let n = Array.length (Fold_state.faces st) in
    let cl = Fold_state.coplanar_clusters st in
    let flaps =
      List.sort_uniq compare (List.init n (fun fi -> cl.(fi)))
      |> List.map (fun id -> List.filter (fun fi -> cl.(fi) = id) (List.init n Fun.id))
    in
    let to_paper fi p = Isometry.apply_point (Isometry.inverse (Fold_state.face_iso2 st fi)) p in
    let paper_axis_in fi =
      match Fold_state.axis_chord_in_face st fi table_axis with
      | Some (p, q) when not (Geom.point_equal p q) -> Some (Geom.line_through p q)
      | _ -> None
    in
    let pieces =
      match extent_geom with
      | Fold_state.MPoint pp ->
          let tp = Fold_state.table_position st pp in
          List.filter_map
            (fun flap ->
              List.find_map
                (fun fi ->
                  let q = to_paper fi tp in
                  if Geom.in_convex_polygon (Fold_state.faces st).(fi) q then
                    Some
                      ( Fold_state.MPoint q,
                        match paper_axis_in fi with
                        | Some l -> l
                        | None -> table_axis )
                  else None)
                flap)
            flaps
      | Fold_state.MSeg (pa, pb) ->
          let ta = Fold_state.table_position st pa
          and tb = Fold_state.table_position st pb in
          let d = { Geom.x = Num.sub tb.Geom.x ta.Geom.x; y = Num.sub tb.Geom.y ta.Geom.y } in
          let param (p : Geom.point) =
            Num.add
              (Num.mul (Num.sub p.Geom.x ta.Geom.x) d.Geom.x)
              (Num.mul (Num.sub p.Geom.y ta.Geom.y) d.Geom.y)
          in
          let len2 = param tb in
          let at t =
            let k = Num.div t len2 in
            { Geom.x = Num.add ta.Geom.x (Num.mul k d.Geom.x);
              y = Num.add ta.Geom.y (Num.mul k d.Geom.y) }
          in
          let nmax a b = if Num.compare a b >= 0 then a else b in
          let nmin a b = if Num.compare a b <= 0 then a else b in
          (* the part of face [fi]'s chord of the axis inside the extent, as
             paper points *)
          let clip fi =
            match
              Geom.clip_line_to_convex table_axis (Fold_state.table_polygon_ccw st fi)
            with
            | None -> []
            | Some (c1, c2) ->
                let t1 = param c1 and t2 = param c2 in
                let lo = nmax Num.zero (nmin t1 t2) and hi = nmin len2 (nmax t1 t2) in
                if Num.compare lo hi < 0 then [ to_paper fi (at lo); to_paper fi (at hi) ]
                else []
          in
          List.filter_map
            (fun flap ->
              match Geom.extreme_pair (List.concat_map clip flap) with
              | Some (a, b) ->
                  (* ordered as the extent runs, from its first point *)
                  let a, b =
                    if
                      Num.compare
                        (param (Fold_state.table_position st a))
                        (param (Fold_state.table_position st b))
                      > 0
                    then (b, a)
                    else (a, b)
                  in
                  Some (Fold_state.MSeg (a, b), Geom.line_through a b)
              | None -> None)
            flaps
    in
    if pieces = [] then Error.fail span "the mark's extent is not on the paper";
    record_pieces pieces
  in
  match Resolve.resolve_mark_extent ctx table_axis ext span with
  | `Full -> record_full ()
  | `Partial (extent_geom, _, _) when layer_opt = None ->
      record_partial_every_layer extent_geom
  | `Partial (extent_geom, rep, paper_axis) ->
      let flap = Resolve.resolve_mark_flap ctx layer_opt rep span in
      dispatch_partial ~flap ~extent_geom ~paper_axis

(* Whether a fold with both side items folds the same way without its
   `moving` (spec diagnostics, "A moving that staying makes redundant warns"), judged on the
   state the fold reads: the span of the item, with the warning when it can
   go. A walk to a crease that `up to` names starts at `moving`, so there it
   says more than the side. *)
let judge_moving (ctx : Ctx.ctx) (span : Error.span) (m : Ast.markable)
    (fs : Ast.fold_spec) (sides : Ast.sides) ~(axis : Geom.line)
    ~(side_override : int option) : (Error.span * Ctx.warning option) option =
  match (fs.Ast.staying, fs.Ast.moving, fs.Ast.spans.Ast.moving_span) with
  | Some _, Some fa, Some item ->
      let references = ctx.references_rev in
      let walks =
        match (fs.Ast.place, fs.Ast.up_to) with
        | None, Some d -> (
            match Resolve.target_of ctx d span with
            | Fold_state.TargetHinged _ -> true
            | Fold_state.TargetFaces _ -> false)
        | _ -> false
      in
      let same_without () =
        match m with
        | Ast.MLine _ -> true
        | Ast.MConstruction c -> (
            try
              let _, pending = Axiom.axis_of ~trace:false ctx span c in
              let k =
                Axiom.select ~trace:false ctx span pending ~fold:true
                  { sides with Ast.s_moving = None }
              in
              Geom.same_line k.Axiom.line axis && k.Axiom.fold_side = side_override
            with Error.Beloch_error _ | Num.Near_miss _ -> false)
      in
      let redundant = (not walks) && same_without () in
      ctx.references_rev <- references;
      let name = Resolve.fstr fa in
      Some
        ( item,
          if redundant then
            Some
              { Ctx.w_span = item;
                w_message =
                  Printf.sprintf
                    "moving %s changes nothing: staying already names the side \
                     that stays"
                    name;
                w_hint = Some (Printf.sprintf "drop (moving %s)" name);
                w_statement = Ctx.stmt_index ctx }
          else None )
  | _ -> None

let eval_fold (ctx : Ctx.ctx) (out : Ast.output) (m : Ast.markable)
    (fs : Ast.fold_spec) (span : Error.span) : unit =
  let sides = { Ast.s_staying = fs.Ast.staying; s_moving = fs.Ast.moving; s_spans = fs.Ast.spans } in
  (* a name bound by `=` folds as its expression does, and the messages and
     the record of the fold keep the operand as the program writes it *)
  let written, m =
    match m with
    | Ast.MLine lo -> (Resolve.lstr lo, Ast.MLine (Resolve.unname ctx lo))
    | Ast.MConstruction _ -> ("", m)
  in
  (* the fold and its frame, then what its `moving` came to: a fold that
     fails reports nothing else *)
  let fold ~axis ~implied ~side_override ~crease_id ~prov =
    let judged = judge_moving ctx span m fs sides ~axis ~side_override in
    run_fold ctx ~span ~axis ~fs ~implied ~side_override ~crease_id ~prov;
    push_frame ctx (Some span);
    match judged with
    | Some (_, Some w) -> ctx.warnings_rev <- w :: ctx.warnings_rev
    | Some (item, None) -> ctx.needed_rev <- item :: ctx.needed_rev
    | None -> ()
  in
  match resolve_markable ctx span out ~fold:true sides m with
  | `Fresh (cid, bind_out, axis, prov, side_override, implied) ->
      (* bind the name AFTER the frame is pushed: a first-fold crease's
         creation step must count that fold (step 1), not the
         pre-fold count (step 0): see scope.line_steps. *)
      fold ~axis ~implied ~side_override ~crease_id:cid ~prov;
      bind_out (Material (cid, axis))
  | `Existing (Ast.LNamed cr)
    when (match lookup_crease ctx cr with
          | Mark _ -> true
          | _ -> false) ->
      (* fold along a MARK: marks never subdivide, so there is no existing
         crease to fold along: materialize a fresh real crease on the
         mark's line. At emit the coincident mark is superseded by this
         crease. *)
      let mark_cid, mark_line =
        match lookup_crease ctx cr with
        | Mark (c, line) -> (c, line)
        | _ -> assert false
      in
      let axis =
        match Fold_state.mark_axis_current !(ctx.state) mark_cid with
        | `Line l -> l
        | `Empty -> mark_line
        | `Bent ->
            Error.fail
              ~hint:
                (Printf.sprintf "narrow it to one piece with &, e.g. %s & .p"
                   written)
              span
              (Printf.sprintf "%s is no longer straight after folding" written)
      in
      let cid, check_axis, bind_out =
        crease_id_for ctx out ~fresh:Fold_state.fresh_crease_id
      in
      check_axis axis;
      let prov : State.provenance option =
        Some { State.axiom = "fold"; sources = [ written ];
               span; name = None; stmt = Ctx.stmt_index ctx }
      in
      fold ~axis ~implied:None
        ~side_override:(Axiom.fold_side_of_line ctx span axis sides)
        ~crease_id:cid ~prov;
      bind_out (Material (cid, axis))
  | `Existing lo ->
      (* fold along an existing material crease.
         The write scores no crease of its own, so the output clause names
         the crease that is already there rather than a fresh id. *)
      let along =
        match lo with
        | Ast.LNamed cr ->
            ignore (lookup_crease ctx cr);
            Resolve.material_cid ctx cr
        | Ast.LFilter _ | Ast.LUnion _ -> (
            match fst (Resolve.bundle_segments ctx lo) with
            | Some c -> c
            | None ->
                Error.fail span
                  "fold folds along one existing crease; the bundle spans \
                   several")
        | _ ->
            Error.fail
              ~hint:"give a crease name, e.g. fold --d or fold --d & .p" span
              "fold folds along an existing crease"
      in
      let axis = Resolve.resolve_line ctx lo in
      let cid, check_axis, bind_out =
        crease_id_for ctx out ~fresh:(fun () -> along)
      in
      check_axis axis;
      let prov : State.provenance option =
        Some
          {
            State.axiom = "fold";
            sources = [ written ];
            span;
            name = None;
            stmt = Ctx.stmt_index ctx;
          }
      in
      fold ~axis ~implied:None
        ~side_override:(Axiom.fold_side_of_line ctx span axis sides)
        ~crease_id:cid ~prov;
      bind_out (Material (cid, axis))

(* One letter item per opening that keeps that opening alone (spec
   reverse-fold, "A tip with several openings needs a letter"): a
   hinge on the spine's line whose letter after the fold differs from its
   letter under every other opening, named by its crease and a named point
   on its segment. Where no named point lies on the segment alone, the item
   names `.p` and says where on the paper it lies. *)
let opening_items (ctx : Ctx.ctx) (st : Fold_state.t)
    (reps : Fold_state.spine_attempt list) : string =
  let hs = Fold_state.hinges st in
  let hinges = List.sort_uniq compare (List.concat_map (fun (a : Fold_state.spine_attempt) -> a.Fold_state.turning) reps) in
  let letter a h = Fold_state.reverse_letter st a h in
  let word = function Fold_state.V -> "valley" | Fold_state.M -> "mountain" | Fold_state.F -> "flat" in
  let crease_name cid =
    List.find_map
      (fun (s : Ctx.scope) ->
        Hashtbl.fold
          (fun name cv acc ->
            match (acc, cv) with
            | None, Ctx.Material (c, _) when c = cid -> Some name
            | _ -> acc)
          s.Ctx.lines None)
      ctx.Ctx.scopes
  in
  let item (a : Fold_state.spine_attempt) =
    match
      List.find_opt
        (fun h ->
          List.for_all (fun b -> b == a || letter b h <> letter a h) reps)
        hinges
    with
    | None -> None
    | Some h -> (
        let cid = hs.(h).Fold_state.crease_id in
        match crease_name cid with
        | None -> None
        | Some name ->
            let segs = Fold_state.crease_segments st cid in
            let pa, pb = Fold_state.hinge_segment st h in
            let alone p =
              List.length
                (List.filter
                   (fun (s : Fold_state.crease_segment) ->
                     Geom.on_segment (s.Fold_state.pa, s.Fold_state.pb) p)
                   segs)
              = 1
              && Geom.on_segment (pa, pb) p
            in
            let named =
              List.find_map
                (fun (s : Ctx.scope) ->
                  Hashtbl.fold
                    (fun n p acc -> if acc = None && alone p then Some n else acc)
                    s.Ctx.points None)
                ctx.Ctx.scopes
            in
            let letter = word (letter a h) in
            Some
              (match named with
              | Some n -> Printf.sprintf "(--%s & .%s %s)" name n letter
              | None ->
                  let mid =
                    { Geom.x = Num.div (Num.add pa.Geom.x pb.Geom.x) (Num.of_int 2);
                      y = Num.div (Num.add pa.Geom.y pb.Geom.y) (Num.of_int 2) }
                  in
                  Printf.sprintf "(--%s & .p %s) with .p at %s" name letter
                    (Resolve.point_str mid)))
  in
  "add one letter, which keeps one opening: "
  ^ String.concat " or "
      (List.map (fun a -> Option.value (item a) ~default:"(no letter tells it apart)") reps)

(* The line a verb folds a tip along, from its axis item: the crease id it
   scores under, the binding step, the axis, the record of the crease, the
   side that folds over where the side items fix it, and the implied
   anchor. *)
let tip_axis (ctx : Ctx.ctx) ~(verb : string) (out : Ast.output) (m : Ast.markable)
    (sides : Ast.sides) (span : Error.span) =
  match resolve_markable ctx span out ~fold:true sides m with
  | `Fresh (cid, bind_out, axis, prov, side, implied) ->
      (cid, bind_out, axis, prov, side, implied)
  | `Existing lo ->
      (match lo with Ast.LNamed cr -> ignore (lookup_crease ctx cr) | _ -> ());
      let axis = Resolve.resolve_line ctx lo in
      let side = Axiom.fold_side_of_line ctx span axis sides in
      let cid, check_axis, bind_out =
        crease_id_for ctx out ~fresh:Fold_state.fresh_crease_id
      in
      check_axis axis;
      let prov : State.provenance option =
        Some { State.axiom = verb; sources = [ Resolve.lstr lo ]; span;
               name = None; stmt = Ctx.stmt_index ctx }
      in
      (cid, bind_out, axis, prov, side, None)

let eval_reverse (ctx : Ctx.ctx) (out : Ast.output) (m : Ast.markable)
    (rs : Ast.reverse_spec) (span : Error.span) : unit =
  let sides = { Ast.s_staying = rs.Ast.rstaying; s_moving = rs.Ast.rmoving; s_spans = rs.Ast.rspans } in
  let cid, bind_out, axis, prov, side, implied =
    tip_axis ctx ~verb:"reverse" out m sides span
  in
  (* the tip: the flap of the anchor, or with no anchor the material on the
     side the side items fixed *)
  let anchor =
    match (rs.Ast.rmoving, implied) with
    | Some fa, _ -> Some fa
    | None, Some p -> Some (Ast.FlapPoint p)
    | None, None -> None
  in
  if anchor = None && side = None then
    Error.fail span "this reverse needs `moving .p` or `staying .q` to name the tip";
  (* the letter items: each names hinges by their crease segments *)
  let letters =
    List.map
      (fun (lo, letter, sp) ->
        let _, segs = Resolve.bundle_segments ctx lo in
        let hs = Fold_state.hinges !(ctx.state) in
        let idx (s : Fold_state.crease_segment) =
          let fa, fb = s.Fold_state.faces in
          let found = ref [] in
          Array.iteri
            (fun i (h : Fold_state.hinge) ->
              if h.Fold_state.fa = fa && h.Fold_state.fb = fb then found := i :: !found)
            hs;
          !found
        in
        (lo, List.concat_map idx segs, (if letter = Ast.MvValley then Fold_state.V else Fold_state.M), sp))
      rs.Ast.rletters
  in
  let move_side, tip = Resolve.tip_faces ctx axis ~anchor ?side span in
  let st = !(ctx.state) and inside = not rs.Ast.outside in
  let hs = Fold_state.hinges st in
  let in_tip i = tip.(hs.(i).Fold_state.fa) && tip.(hs.(i).Fold_state.fb) in
  (* a letter on a crease that a fold ran along without folding it: the hinges
     there belong to the crease of that fold *)
  let own_crease lo =
    let along l i =
      let ta, tb = Fold_state.hinge_table_segment st i in
      in_tip i
      && Num.sign hs.(i).Fold_state.angle <> 0
      && Geom.side_of_line l ta = 0
      && Geom.side_of_line l tb = 0
    in
    let rec crease = function
      | Ast.LNamed cr -> (
          match lookup_crease ctx cr with
          | Bundle expr -> crease expr
          (* the scope has no name for a captured crease to write `into` *)
          | (Material (_, l) | Mark (_, l)) when not (is_captured cr.Ast.cname) ->
              Some (cr.Ast.cname, l)
          | Material _ | Mark _ | Edge _ -> None)
      | Ast.LFilter (b, _, _) -> crease b
      | _ -> None
    in
    match crease lo with
    | Some (n, l) when List.exists (along l) (List.init (Array.length hs) Fun.id) ->
        Some
          (Printf.sprintf
             "the fold along --%s scored a crease of its own; write into --%s in \
              that fold" n n)
    | _ -> None
  in
  let letters =
    List.map
      (fun (lo, ids, l, sp) ->
        match List.filter in_tip ids with
        | [] ->
            Error.fail ?hint:(own_crease lo) sp
              "the letter names no hinge of the tip"
        | ids -> (ids, l))
      letters
  in
  let attempts =
    Reverse.attempts ~cid st ~axis ~move_side ~tip ~inside ~prov
  in
  (* an opening is kept where every lettered hinge takes its letter *)
  let keeps (a : Fold_state.spine_attempt) =
    List.for_all
      (fun (ids, l) -> List.for_all (fun i -> Fold_state.reverse_letter st a i = l) ids)
      letters
  in
  let terms, states = Trace.reverse_write st ~axis ~move_side ~tip ~inside ~keeps attempts in
  Ctx.record_write ctx terms states;
  (match Fold_state.reverse_of_attempts (List.filter keeps attempts) with
  | Ok st -> ctx.state := st
  | Error (Fold_state.Invalid (Fold_state.Taco_tortilla { tortilla; _ })) ->
      Error.fail span (Printf.sprintf "reversing the tip would pierce layer %d" tortilla)
  | Error (Fold_state.Invalid (Fold_state.Taco_taco (_, _))) ->
      Error.fail span "reversing the tip would pierce another layer"
  | Error (Fold_state.Several_openings reps as e) ->
      Error.fail ~hint:(opening_items ctx st reps) span
        (Fold_state.reverse_failure_to_string e)
  | Error e -> Error.fail span (Fold_state.reverse_failure_to_string e));
  push_frame ctx (Some span);
  bind_out (Material (cid, axis))

(* `unfold` (spec folds, "unfold turns its layers as one block and opens
   the hinges on the axis"): the moving layers cross the axis, so every hinge on
   it between a moving and a staying layer opens. The moving set is the one
   `def-fold` gives for a depth: the flap `up to` names, else the flap
   `moving` names, every layer outward of it (above, or below for
   `(moving … down)`) and every layer joined to those by a hinge off the axis. With
   `staying` alone, the same closure run inward from the flap `staying` names
   is what stays, and every other layer on its side moves. *)
let eval_unfold (ctx : Ctx.ctx) (lo : Ast.line_operand) (fs : Ast.fold_spec)
    (span : Error.span) : unit =
  (match lo with
  | Ast.LNamed cr ->
      ignore (lookup_crease ctx cr)
  | _ -> ());
  let axis = Resolve.resolve_line ctx lo in
  let st = !(ctx.state) in
  let n = Array.length (Fold_state.faces st) in
  let valley = fs.Ast.direction = Ast.Valley in
  let stayer =
    match fs.Ast.staying with
    | None -> None
    | Some (Ast.StayPoint p) -> Some p
    | Some _ ->
        Error.fail ~hint:"write (staying .p)" span
          "the staying of unfold names a point of a layer that stays"
  in
  let depth = match fs.Ast.up_to with Some d -> Some d | None -> fs.Ast.moving in
  let move_side =
    match (fs.Ast.moving, depth, stayer) with
    | Some fa, _, _ | None, Some fa, _ -> Resolve.default_move_side ctx axis fa span
    | None, None, Some p ->
        let s = Geom.side_of_line axis (Resolve.table_of ctx p) in
        if s = 0 then Error.fail span "the staying point lies on the axis" else s
    | None, None, None ->
        Error.fail
          ~hint:"name a layer that turns with (moving .p), or one that stays with (staying .q)"
          span "unfold needs to know which layers turn over the line"
  in
  let cand f =
    Array.length
      (Geom.clip_convex_halfplane axis move_side (Fold_state.table_polygon st f))
    >= 3
  in
  let scope ~valley ~anchor target =
    match Fold_state.select_scope st ~axis ~move_side ~valley ~anchor ~target with
    | Ok m -> m
    | Error (msg, hint) -> Error.fail ?hint span msg
  in
  let moving =
    match depth with
    | Some d ->
        let target = Resolve.target_of ctx d span in
        let anchor =
          match (target, fs.Ast.moving) with
          | Fold_state.TargetHinged _, Some fa -> (
              match Resolve.anchor_faces ctx fa span with
              | [] -> None
              | f :: _ as fs -> Some (Option.value (List.find_opt cand fs) ~default:f))
          | _ -> None
        in
        scope ~valley ~anchor target
    | None ->
        let p = Option.get stayer in
        let stay =
          scope ~valley:(not valley) ~anchor:None
            (Resolve.target_of ctx (Ast.FlapPoint p) span)
        in
        Array.init n (fun f -> cand f && not stay.(f))
  in
  (match (stayer, depth) with
  | Some p, Some _ ->
      if
        List.exists
          (fun f -> moving.(f))
          (Resolve.resolve_flap_cluster ctx (Ast.FlapPoint p) span)
      then
        Error.fail span
          (Printf.sprintf "the layer of %s that staying names would turn with the moving layers"
             (Resolve.pstr p))
  | _ -> ());
  let hs = Fold_state.hinges st in
  let on_axis hi =
    let a, b = Fold_state.hinge_table_segment st hi in
    Geom.side_of_line axis a = 0 && Geom.side_of_line axis b = 0
  in
  let between hi = moving.(hs.(hi).Fold_state.fa) <> moving.(hs.(hi).Fold_state.fb) in
  let hinge_ids = List.init (Array.length hs) Fun.id in
  (* A moving layer that runs across the axis, or meets a staying layer at a
     flat hinge on it, would be folded there instead of crossing it whole. *)
  if
    List.exists
      (fun f -> moving.(f) && Geom.line_cuts_polygon axis (Fold_state.table_polygon_ccw st f))
      (List.init n Fun.id)
  then
    Error.fail ~hint:"fold along the line to crease that layer" span
      "a layer that unfold moves runs across the axis, so part of it would \
       not cross it; unfold turns layers over whole";
  if
    List.exists
      (fun hi -> between hi && on_axis hi && Num.sign hs.(hi).Fold_state.angle = 0)
      hinge_ids
  then
    Error.fail
      ~hint:"fold along the line: it folds the flat hinges on it and opens the folded ones"
      span
      "a layer that unfold moves lies flat beside a layer that stays across \
       the axis, so it would not cross the axis alone: turning it over folds \
       the hinge between them";
  (match Fold_state.scoped_fold_hinge_closed st ~axis ~move_side ~moving_parents:moving with
  | Ok () -> ()
  | Error t -> tear_error span t);
  if not (List.exists (fun hi -> between hi && on_axis hi) hinge_ids) then
    Error.fail
      ~hint:"name fewer layers with moving or up to, or a layer that stays with staying"
      span
      "no hinge on the axis lies between a layer that moves and one that \
       stays, so unfold would open none";
  let placement = if valley then Fold_state.Top else Fold_state.Bottom in
  Ctx.record_write ctx (Trace.fold_terms st ~axis ~move_side ~moving placement) [];
  (match
     Axis_fan.fold_blocks ~blocks:[ (moving, placement) ] st ~axis ~move_side
       ~prov:None
   with
  | Ok st' -> ctx.state := st'
  | Error (Fold_state.Taco_tortilla { tortilla; _ }) ->
      Error.fail ~hint:"turn the layers the other way with (moving … down) or (moving … up), or name more of them"
        span (Printf.sprintf "turning these layers over would pierce layer %d" tortilla)
  | Error (Fold_state.Taco_taco (_, _)) ->
      Error.fail ~hint:"turn the layers the other way with (moving … down) or (moving … up), or name more of them"
        span "turning these layers over would pierce another layer"
  | Error v -> Error.fail span (Fold_state.violation_to_string v));
  push_frame ctx (Some span)
