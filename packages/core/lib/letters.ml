(* Letter parameters (spec names, "A definition takes a letter as a bare
   name"). A letter is no value of the state, so an application writes it into
   the statements of the body before they run. *)

let letter (env : (string * Ast.mv_constraint) list) (mv : Ast.mv_constraint) :
    Ast.mv_constraint =
  match mv with
  | Ast.MvParam (k, sp) -> (
      match List.assoc_opt k env with
      | Some mv -> mv
      | None ->
          Error.fail ~hint:"write mountain or valley, or name a letter parameter" sp
            (Printf.sprintf "`%s` is no letter" k))
  | Ast.MvFree | Ast.MvMountain | Ast.MvValley -> mv

(* [bind env stmt] is [stmt] with every letter parameter replaced by its letter
   in [env]; a name [env] does not hold is an error at the name. *)
let bind (env : (string * Ast.mv_constraint) list) (stmt : Ast.stmt) : Ast.stmt =
  let l = letter env in
  match stmt with
  | Ast.Reverse (out, axis, rs, sp) ->
      let rletters = List.map (fun (lo, mv, sp) -> (lo, l mv, sp)) rs.Ast.rletters in
      Ast.Reverse (out, axis, { rs with Ast.rletters }, sp)
  | Ast.Flatten (out, rays, overs, staying, emergent, sp) ->
      let ray (r : Ast.collapse_elem) = { r with Ast.cdir = l r.Ast.cdir } in
      Ast.Flatten (out, List.map ray rays, overs, staying, emergent, sp)
  | Ast.FlattenFans (out, fans, overs, staying, sp) ->
      let ray (r : Ast.fan_ray) = { r with Ast.fdir = l r.Ast.fdir } in
      let fan (f : Ast.fan) = { f with Ast.fan_rays = List.map ray f.Ast.fan_rays } in
      Ast.FlattenFans (out, List.map fan fans, overs, staying, sp)
  | Ast.Apply (inst, name, args, sp) ->
      let arg = function
        | Ast.ALetter (mv, sp) -> Ast.ALetter (l mv, sp)
        | (Ast.APoint _ | Ast.ALine _) as a -> a
      in
      Ast.Apply (inst, name, List.map arg args, sp)
  | Ast.Annotation _ | Ast.Mark _ | Ast.Fold _ | Ast.Unfold _ | Ast.BindBundle _
  | Ast.Point _ | Ast.Flip _ | Ast.Def _ | Ast.Export _ | Ast.Squash _ | Ast.Reorder _ | Ast.Sink _ ->
      stmt
