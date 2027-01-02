(** Item classification. See items.mli for the module's place in the graph. *)

open Ast

let slot (verb : string) (head : string) (cell : 'a option ref)
    (span : Error.span) (v : 'a) : unit =
  match !cell with
  | Some _ -> Error.fail span (Printf.sprintf "only one %s item per %s" head verb)
  | None -> cell := Some v

let reject (verb : string) (head : string) (span : Error.span) : 'a =
  Error.fail span (Printf.sprintf "%s takes no (%s) item" verb head)

(* The word a message names an item by: its head token where it has one, its
   slot otherwise. *)
let head_of (it : raw_item) : string =
  match it with
  | RiConstruction _ -> "construction"
  | RiLine _ -> "axis"
  | RiMoving _ | RiMovingDir _ -> "moving"
  | RiUpTo _ -> "up to"
  | RiLetter (MvMountain, _) -> "mountain"
  | RiLetter (_, _) -> "valley"
  | RiPlace (PlaceOver, _, _) -> "over"
  | RiPlace (PlaceUnder, _, _) -> "under"
  | RiOutside _ -> "outside"
  | RiOn _ -> "on"
  | RiExtent (Between _, _) -> "between"
  | RiExtent (_, _) -> "at"
  | RiOrder _ -> "order"
  | RiStaying _ -> "staying"
  | RiEmergent _ -> "emergent"
  | RiAlignment _ -> "alignment"
  | RiFan _ -> "fan"

let span_of (it : raw_item) : Error.span =
  match it with
  | RiConstruction (_, _, sp)
  | RiLine (_, _, sp)
  | RiMoving (_, sp)
  | RiMovingDir (_, _, sp)
  | RiUpTo (_, sp)
  | RiLetter (_, sp)
  | RiPlace (_, _, sp)
  | RiOutside sp
  | RiOn (_, sp)
  | RiExtent (_, sp)
  | RiOrder (_, _, sp)
  | RiStaying (_, sp)
  | RiEmergent (_, sp)
  | RiAlignment (_, _, sp)
  | RiFan (_, _, _, sp) ->
      sp

let refuse (verb : string) (it : raw_item) : 'a =
  reject verb (head_of it) (span_of it)

(* ---- the axis slot, shared by mark, fold and reverse ---- *)

(* `(--d mountain)` is a ray item's spelling; under a verb that takes an axis
   the letter has no slot to go to. *)
let no_letter (mv : mv_constraint) (sp : Error.span) : unit =
  match mv with
  | MvFree -> ()
  | MvMountain | MvValley | MvParam _ ->
      Error.fail ~hint:"write (mountain) as its own item" sp
        "an axis item takes no mountain or valley"

let axis_item (verb : string) (cell : markable option ref) (it : raw_item) : bool
    =
  match it with
  | RiConstruction (c, mv, sp) ->
      no_letter mv sp;
      slot verb "axis" cell sp (MConstruction c);
      true
  | RiLine (lo, mv, sp) ->
      no_letter mv sp;
      slot verb "axis" cell sp (MLine lo);
      true
  | _ -> false

let need_axis (verb : string) (cell : markable option ref) (span : Error.span) :
    markable =
  match !cell with
  | Some m -> m
  | None ->
      Error.fail span
        (Printf.sprintf "%s needs an axis item: a construction or a crease" verb)

let direction_of (mv : mv_constraint) : direction =
  match mv with MvMountain -> Mountain | MvValley | MvFree | MvParam _ -> Valley

(* ---- the side items, shared by every statement over a construction ---- *)

(* `(staying …)` and `(moving …)` name the side that stays and the side that
   folds over (spec selection, "staying and moving name opposite sides"). *)
let side_item (verb : string) ~(staying : (stay * Error.span) option ref)
    ~(moving : (flap_arg * Error.span) option ref) (it : raw_item) : bool =
  match it with
  | RiStaying ([ t ], sp) ->
      slot verb "staying" staying sp (t, sp);
      true
  | RiStaying (_, sp) ->
      Error.fail ~hint:"name one of them" sp
        (Printf.sprintf
           "the staying of %s names one point or one line, on the side that stays" verb)
  | RiMoving (fa, sp) ->
      slot verb "moving" moving sp (fa, sp);
      true
  | RiMovingDir (_, up, sp) ->
      Error.fail ~hint:"drop it; a fold places its layers with (mountain)" sp
        (Printf.sprintf
           "%s takes no direction on moving: `%s` selects the layers of unfold"
           verb (if up then "up" else "down"))
  | _ -> false

(* the side items a verb collected, apart from where they stand *)
let sides_of staying moving : sides =
  { s_staying = Option.map fst !staying; s_moving = Option.map fst !moving;
    s_spans = { staying_span = Option.map snd !staying; moving_span = Option.map snd !moving } }

(* ---- the verbs, and the binding of a construction ---- *)

(* A name with -- holds a crease (spec names,
   "A name with two dashes holds a crease or a paper edge"), so [--l = (…)]
   scores nothing and binds nothing. *)
let bind (name : string) (_ : construction) (_ : raw_item list)
    (span : Error.span) : stmt =
  Error.fail
    ~hint:(Printf.sprintf "score it with mark (…) as --%s" name)
    span
    (Printf.sprintf "--%s = (…) binds no crease" name)

let mark (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "mark" in
  let axis = ref None
  and layer = ref None
  and extent = ref None
  and intent = ref None
  and staying = ref None
  and moving = ref None in
  List.iter
    (fun it ->
      if not (axis_item verb axis it || side_item verb ~staying ~moving it) then
        match it with
        | RiOn (fa, sp) -> slot verb "on" layer sp fa
        | RiExtent (e, sp) -> slot verb "extent" extent sp e
        | RiLetter (mv, sp) -> slot verb "intent" intent sp (direction_of mv)
        | it -> refuse verb it)
    items;
  Mark
    ( out,
      need_axis verb axis span,
      Option.value !extent ~default:Full,
      Option.value !intent ~default:Valley,
      !layer,
      sides_of staying moving,
      span )

let fold (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "fold" in
  let axis = ref None
  and moving = ref None
  and staying = ref None
  and up_to = ref None
  (* the placement slot holds one value: `over`/`under` a flap, or the
     bottom that `(mountain)` names *)
  and bottom = ref None
  and place = ref None in
  List.iter
    (fun it ->
      if not (axis_item verb axis it || side_item verb ~staying ~moving it) then
        match it with
        | RiUpTo (fa, sp) -> slot verb "up to" up_to sp (fa, sp)
        | RiLetter (MvMountain, sp) -> slot verb "placement" bottom sp sp
        | RiPlace (d, fa, sp) -> slot verb "placement" place sp (d, fa)
        | it -> refuse verb it)
    items;
  (match (!place, !bottom) with
  | Some _, Some sp ->
      Error.fail ~hint:"drop mountain" sp "a placed fold derives its direction"
  | _ -> ());
  Fold
    ( out,
      need_axis verb axis span,
      {
        moving = Option.map fst !moving;
        staying = Option.map fst !staying;
        spans = (sides_of staying moving).s_spans;
        up_to = Option.map fst !up_to;
        direction = (if !bottom = None then Valley else Mountain);
        place = !place;
      },
      span )

let reverse (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "reverse" in
  let axis = ref None and moving = ref None and staying = ref None
  and outside = ref None and letters = ref [] in
  List.iter
    (fun it ->
      match it with
      | RiLine (lo, (MvMountain | MvValley | MvParam _ as mv), sp) ->
          letters := (lo, mv, sp) :: !letters
      | _ ->
          if not (axis_item verb axis it || side_item verb ~staying ~moving it) then
            match it with
            | RiOutside sp -> slot verb "outside" outside sp ()
            | it -> refuse verb it)
    items;
  Reverse
    ( out,
      need_axis verb axis span,
      (let sd = sides_of staying moving in
       { rmoving = sd.s_moving; rstaying = sd.s_staying; outside = !outside <> None;
         rletters = List.rev !letters; rspans = sd.s_spans }),
      span )

(* `unfold` opens hinges that are already there (spec folds,
   "unfold turns layers back over a scored crease"): its axis is a line
   the program has, and it scores no crease, so it takes no construction and
   no output clause. Its items are those of `fold` without a placement beside
   the stack. *)
let unfold (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "unfold" in
  let axis = ref None and moving = ref None and staying = ref None
  and up_to = ref None and down = ref false in
  List.iter
    (fun it ->
      match it with
      | RiConstruction (_, _, sp) ->
          Error.fail ~hint:"name the crease the hinges lie on" sp
            "unfold opens hinges on a crease the program already has; it takes \
             a crease, not a construction"
      | RiMovingDir (fa, up, sp) ->
          slot verb "moving" moving sp (fa, sp);
          if not up then down := true
      | RiLetter (MvMountain, sp) ->
          Error.fail ~hint:"write (moving .p down) to turn the layers below .p with it" sp
            "unfold takes no (mountain): the direction of its layers goes on \
             moving, as (moving … down)"
      | _ ->
          if not (axis_item verb axis it || side_item verb ~staying ~moving it) then
            match it with
            | RiUpTo (fa, sp) -> slot verb "up to" up_to sp (fa, sp)
            | it -> refuse verb it)
    items;
  (match out with
  | Anonymous -> ()
  | Named (_, _, sp) | Into (_, sp) ->
      Error.fail sp "unfold scores no crease, so it takes no as or into");
  let lo =
    match need_axis verb axis span with
    | MLine lo -> lo
    | MConstruction _ -> assert false
  in
  Unfold
    ( lo,
      {
        moving = Option.map fst !moving;
        staying = Option.map fst !staying;
        spans = (sides_of staying moving).s_spans;
        up_to = Option.map fst !up_to;
        direction = (if !down then Mountain else Valley);
        place = None;
      },
      span )

(* A fan item takes rays: a line or a construction, each with an optional
   letter (spec multifold, "A ray of a fan item is a line or a construction"),
   and at most one `up to` (spec multifold,
   "A fan with up to folds every layer down to a flap"). *)
let fan (at : point_operand option) (items : raw_item list)
    (bind : (string * Error.span) option) (span : Error.span) : fan =
  (match (at, bind) with
  | Some _, Some (_, sp) ->
      Error.fail ~hint:"drop at or as" sp
        "a fan names its vertex with at or binds it with as, not both"
  | _ -> ());
  let up_to = ref None in
  let ray it =
    match it with
    | RiLine (lo, mv, sp) -> Some { fray = MLine lo; fdir = mv; fspan = sp }
    | RiConstruction (c, mv, sp) -> Some { fray = MConstruction c; fdir = mv; fspan = sp }
    | RiUpTo (fa, sp) ->
        slot "fan" "up to" up_to sp fa;
        None
    | it ->
        Error.fail ~hint:"put it beside the fan, as an item of the flatten"
          (span_of it)
          (Printf.sprintf "a fan takes rays and up to only, not a (%s) item"
             (head_of it))
  in
  let rays = List.filter_map ray items in
  if rays = [] then Error.fail span "a fan needs at least one ray";
  { fan_at = at; fan_rays = rays; fan_up_to = !up_to; fan_as = bind; fan_span = span }

let flatten (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "flatten" in
  (* rays and orders are accumulated reversed and restored, so that the
     messages that name the items list them in source order *)
  let rays = ref [] and overs = ref [] and staying = ref None in
  let fans = ref [] and emergent = ref None in
  List.iter
    (fun it ->
      match it with
      | RiEmergent (p, sp) -> slot verb "emergent" emergent sp (p, sp)
      | RiLine (lo, mv, _) -> rays := { cline = lo; cdir = mv } :: !rays
      | RiFan (at, its, bind, sp) -> fans := fan at its bind sp :: !fans
      | RiOrder (u, l, _) -> overs := (u, l) :: !overs
      | RiStaying (ss, sp) ->
          slot verb "staying" staying sp
            (List.map
               (function
                 | StayPoint p -> p
                 | StayLine _ ->
                     Error.fail ~hint:"list the points: (staying .p .q)" sp
                       "the staying of flatten takes points on the anchor, which \
                        name the sector that stays")
               ss)
      | RiOn (_, sp) ->
          Error.fail
            ~hint:"name the part that stays with (staying .p), or fold the layers \
                   under a fan's vertex with (up to <flap>) in the fan"
            sp "flatten takes no (on) item"
      | RiPlace (_, _, sp) as it ->
          Error.fail ~hint:"order two layers with (.p over .q)" sp
            (Printf.sprintf "flatten takes no (%s) item" (head_of it))
      | it -> refuse verb it)
    items;
  match (!rays, !fans) with
  | [], [] -> Error.fail span "flatten needs at least one ray item"
  | _ :: _, _ :: _ ->
      Error.fail ~hint:"move the rays into a fan item" span
        "a flatten takes ray items or fan items, not both"
  | rays, [] ->
      Flatten
        (out, List.rev rays, List.rev !overs, !staying, Option.map fst !emergent, span)
  | [], fans ->
      Option.iter
        (fun (_, sp) ->
          Error.fail ~hint:"drop the emergent item" sp
            "a flatten of fan items has no emergent ray")
        !emergent;
      FlattenFans (out, List.rev fans, List.rev !overs, !staying, span)

(* `squash` takes one bare alignment, the line of its spine onto its target
   (spec squash, "squash takes a bare alignment of its spine"), and any number
   of `(.p over .q)` (spec multifold, "An over item orders the faces of its two
   points"): the spine names the anchor (spec multifold,
   "A reverse or squash fan sits at a point of the projective table"). *)
let squash (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "squash" in
  let alignment = ref None and overs = ref [] in
  List.iter
    (fun it ->
      match it with
      | RiOrder (u, l, _) -> overs := (u, l) :: !overs
      | RiAlignment (spine, target, sp) ->
          slot verb "alignment" alignment sp (spine, target)
      | RiConstruction (_, _, sp) ->
          Error.fail ~hint:"write (--l onto --m) without map or align" sp
            "squash completes the alignment with the fold line through the \
             vertex; it takes no construction"
      | it -> refuse verb it)
    items;
  match !alignment with
  | Some (spine, target) -> Squash (out, spine, target, List.rev !overs, span)
  | None ->
      Error.fail span
        "squash needs its alignment item: (--l onto --m) or (--l onto .p)"

(* `sink` takes the sink line, the point that goes in, and an `over` or
   `under` per flap the point does not straddle (spec sink). *)
let sink (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "sink" in
  let axis = ref None and moving = ref None and places = ref [] in
  List.iter
    (fun it ->
      if not (axis_item verb axis it) then
        match it with
        | RiMoving (FlapPoint po, sp) -> slot verb "moving" moving sp (po, sp)
        | RiMoving (_, sp) ->
            Error.fail ~hint:"write (moving .o) with the closed point .o" sp
              "sink pushes a point in; moving names that point"
        | RiPlace (d, fa, sp) -> places := (d, fa, sp) :: !places
        | it -> refuse verb it)
    items;
  let axis = need_axis verb axis span in
  match !moving with
  | None ->
      Error.fail ~hint:"write (moving .o) with the closed point .o" span
        "sink needs the point that goes in"
  | Some (point, sp) ->
      Sink
        ( out, axis,
          { point; places = List.rev !places;
            sspans = { staying_span = None; moving_span = Some sp } },
          span )

let flip (items : raw_item list) (out : output) (span : Error.span) : stmt =
  (match items with
  | it :: _ -> Error.fail (span_of it) "flip takes no items"
  | [] -> ());
  (match out with
  | Anonymous -> ()
  | Named (_, _, sp) | Into (_, sp) ->
      Error.fail sp "flip scores no crease, so it takes no as or into");
  Flip span

(* `reorder` takes the creases its flap hangs on, a (moving <flap>) and any
   number of `(.p over .q)`. *)
let reorder (items : raw_item list) (out : output) (span : Error.span) : stmt =
  let verb = "reorder" in
  (match out with
  | Anonymous -> ()
  | Named (_, _, sp) | Into (_, sp) ->
      Error.fail sp "reorder scores no crease, so it takes no as or into");
  let creases = ref [] and moving = ref None and staying = ref None in
  let overs = ref [] in
  List.iter
    (fun it ->
      match it with
      | RiOrder (u, l, _) -> overs := (u, l) :: !overs
      | RiLine (lo, mv, sp) ->
          no_letter mv sp;
          creases := lo :: !creases
      | RiConstruction (_, _, sp) ->
          Error.fail ~hint:"name the crease the flap hangs on" sp
            "reorder takes a crease, not a construction"
      | RiStaying _ -> refuse verb it
      | it ->
          if not (side_item verb ~staying ~moving it) then refuse verb it)
    items;
  match (List.rev !creases, !moving) with
  | [], _ ->
      Error.fail span "reorder needs an axis item: a construction or a crease"
  | los, Some (fa, _) -> Reorder (los, fa, List.rev !overs, span)
  | _, None ->
      Error.fail ~hint:"name the flap with (moving .p)" span
        "reorder needs to know which flap takes another place"
