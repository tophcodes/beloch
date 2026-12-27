// Lean compiler output
// Module: Model.Split
// Imports: public import Init public meta import Init
#include <lean/lean.h>
#if defined(__clang__)
#pragma clang diagnostic ignored "-Wunused-parameter"
#pragma clang diagnostic ignored "-Wunused-label"
#elif defined(__GNUC__) && !defined(__CLANG__)
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wunused-label"
#pragma GCC diagnostic ignored "-Wunused-but-set-variable"
#endif
#ifdef __cplusplus
extern "C" {
#endif
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
lean_object* l_instDecidableEqFin___boxed(lean_object*, lean_object*, lean_object*);
lean_object* l_instDecidableEqBool___boxed(lean_object*, lean_object*);
uint8_t l_instDecidableEqProd___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t l_Bool_instDecidableForallOfDecidablePred___redArg(lean_object*);
uint8_t l_Nat_decidableForallFin___redArg(lean_object*, lean_object*);
lean_object* lean_nat_mod(lean_object*, lean_object*);
lean_object* l_List_get___redArg(lean_object*, lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
lean_object* lean_nat_sub(lean_object*, lean_object*);
lean_object* l_Fin_sub(lean_object*, lean_object*, lean_object*);
uint8_t l_Nat_decidableExistsFin___redArg(lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx___redArg(lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorElim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorElim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorElim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_old_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_old_elim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_old_elim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_new_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_new_elim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_new_elim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_parent___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_parent___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_parent(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_parent___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_split___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_State_split___redArg___lam__1(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_split___redArg___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_split___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_split(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_split___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_frame___lam__0(lean_object*);
static const lean_closure_object lp_model_Strip_frame___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_frame___lam__0, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_frame___closed__0 = (const lean_object*)&lp_model_Strip_frame___closed__0_value;
static const lean_ctor_object lp_model_Strip_frame___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&lp_model_Strip_frame___closed__0_value),((lean_object*)&lp_model_Strip_frame___closed__0_value)}};
static const lean_object* lp_model_Strip_frame___closed__1 = (const lean_object*)&lp_model_Strip_frame___closed__1_value;
LEAN_EXPORT const lean_object* lp_model_Strip_frame = (const lean_object*)&lp_model_Strip_frame___closed__1_value;
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableInside(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableInside___boxed(lean_object*, lean_object*, lean_object*);
static lean_once_cell_t lp_model_Strip_par___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__0;
static lean_once_cell_t lp_model_Strip_par___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__1;
static lean_once_cell_t lp_model_Strip_par___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__2;
static lean_once_cell_t lp_model_Strip_par___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__3;
static lean_once_cell_t lp_model_Strip_par___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__4;
static lean_once_cell_t lp_model_Strip_par___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__5;
static lean_once_cell_t lp_model_Strip_par___closed__6_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_par___closed__6;
LEAN_EXPORT lean_object* lp_model_Strip_par(lean_object*);
static lean_once_cell_t lp_model_Strip_move___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* lp_model_Strip_move___closed__0;
LEAN_EXPORT lean_object* lp_model_Strip_move(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_move___boxed(lean_object*, lean_object*);
static const lean_ctor_object lp_model_Strip_height___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* lp_model_Strip_height___closed__0 = (const lean_object*)&lp_model_Strip_height___closed__0_value;
static const lean_ctor_object lp_model_Strip_height___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&lp_model_Strip_height___closed__0_value)}};
static const lean_object* lp_model_Strip_height___closed__1 = (const lean_object*)&lp_model_Strip_height___closed__1_value;
static const lean_ctor_object lp_model_Strip_height___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(2) << 1) | 1)),((lean_object*)&lp_model_Strip_height___closed__1_value)}};
static const lean_object* lp_model_Strip_height___closed__2 = (const lean_object*)&lp_model_Strip_height___closed__2_value;
LEAN_EXPORT lean_object* lp_model_Strip_height(lean_object*);
static const lean_ctor_object lp_model_Strip_instDecidableWhole___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(2) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* lp_model_Strip_instDecidableWhole___closed__0 = (const lean_object*)&lp_model_Strip_instDecidableWhole___closed__0_value;
static const lean_ctor_object lp_model_Strip_instDecidableWhole___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableWhole___closed__0_value)}};
static const lean_object* lp_model_Strip_instDecidableWhole___closed__1 = (const lean_object*)&lp_model_Strip_instDecidableWhole___closed__1_value;
static const lean_ctor_object lp_model_Strip_instDecidableWhole___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableWhole___closed__1_value)}};
static const lean_object* lp_model_Strip_instDecidableWhole___closed__2 = (const lean_object*)&lp_model_Strip_instDecidableWhole___closed__2_value;
static const lean_ctor_object lp_model_Strip_instDecidableWhole___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(4) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* lp_model_Strip_instDecidableWhole___closed__3 = (const lean_object*)&lp_model_Strip_instDecidableWhole___closed__3_value;
static const lean_ctor_object lp_model_Strip_instDecidableWhole___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(2) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableWhole___closed__3_value)}};
static const lean_object* lp_model_Strip_instDecidableWhole___closed__4 = (const lean_object*)&lp_model_Strip_instDecidableWhole___closed__4_value;
static const lean_ctor_object lp_model_Strip_instDecidableWhole___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableWhole___closed__4_value)}};
static const lean_object* lp_model_Strip_instDecidableWhole___closed__5 = (const lean_object*)&lp_model_Strip_instDecidableWhole___closed__5_value;
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableWhole(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableWhole___boxed(lean_object*, lean_object*);
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(3) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__0 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__0_value;
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(2) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableCut___closed__0_value)}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__1 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__1_value;
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableCut___closed__1_value)}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__2 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__2_value;
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableCut___closed__2_value)}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__3 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__3_value;
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(3) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableWhole___closed__3_value)}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__4 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__4_value;
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(2) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableCut___closed__4_value)}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__5 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__5_value;
static const lean_ctor_object lp_model_Strip_instDecidableCut___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1)),((lean_object*)&lp_model_Strip_instDecidableCut___closed__5_value)}};
static const lean_object* lp_model_Strip_instDecidableCut___closed__6 = (const lean_object*)&lp_model_Strip_instDecidableCut___closed__6_value;
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableCut(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableCut___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__0(lean_object*, lean_object*, uint8_t);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__1___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___boxed(lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___lam__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg(lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___boxed(lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableExistsGermOfDecidablePred(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableExistsGermOfDecidablePred___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_before___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_before___lam__0___boxed(lean_object*, lean_object*);
static const lean_closure_object lp_model_Strip_before___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_before___lam__0___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_before___closed__0 = (const lean_object*)&lp_model_Strip_before___closed__0_value;
static const lean_closure_object lp_model_Strip_before___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_move___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_before___closed__1 = (const lean_object*)&lp_model_Strip_before___closed__1_value;
static const lean_ctor_object lp_model_Strip_before___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&lp_model_Strip_before___closed__1_value),((lean_object*)&lp_model_Strip_before___closed__0_value)}};
static const lean_object* lp_model_Strip_before___closed__2 = (const lean_object*)&lp_model_Strip_before___closed__2_value;
LEAN_EXPORT const lean_object* lp_model_Strip_before = (const lean_object*)&lp_model_Strip_before___closed__2_value;
LEAN_EXPORT lean_object* lp_model_Strip_after___lam__0(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_after___lam__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_after___lam__1___boxed(lean_object*, lean_object*);
static const lean_closure_object lp_model_Strip_after___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_after___lam__0, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_after___closed__0 = (const lean_object*)&lp_model_Strip_after___closed__0_value;
static const lean_closure_object lp_model_Strip_after___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_after___lam__1___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_after___closed__1 = (const lean_object*)&lp_model_Strip_after___closed__1_value;
static const lean_ctor_object lp_model_Strip_after___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&lp_model_Strip_after___closed__0_value),((lean_object*)&lp_model_Strip_after___closed__1_value)}};
static const lean_object* lp_model_Strip_after___closed__2 = (const lean_object*)&lp_model_Strip_after___closed__2_value;
LEAN_EXPORT const lean_object* lp_model_Strip_after = (const lean_object*)&lp_model_Strip_after___closed__2_value;
static const lean_closure_object lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*1, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_instDecidableEqFin___boxed, .m_arity = 3, .m_num_fixed = 1, .m_objs = {((lean_object*)(((size_t)(5) << 1) | 1))} };
static const lean_object* lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0 = (const lean_object*)&lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0_value;
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsFin___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsFin___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsFin___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsFin___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsFin(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsFin___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsNbhdFin___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsNbhdFin___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsNbhdFin(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsNbhdFin___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableHingeFin___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableHingeFin___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableHingeFin(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableHingeFin___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFlatHingeFin___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFlatHingeFin___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFlatHingeFin___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFlatHingeFin___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFlatHingeFin(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFlatHingeFin___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFoldedHingeFin___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFoldedHingeFin___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFoldedHingeFin(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFoldedHingeFin___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableNonInterleaving(uint8_t, uint8_t, uint8_t, uint8_t);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableNonInterleaving___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__1___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_closure_object lp_model_Strip_instDecidableOrderFin___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_instDecidableOrderFin___lam__1___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_instDecidableOrderFin___closed__0 = (const lean_object*)&lp_model_Strip_instDecidableOrderFin___closed__0_value;
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__3(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__1(lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__2(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__5(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin___lam__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin___lam__2(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__1(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__0(lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__2(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__1(lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__2(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__5(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatBefore___aux__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatBefore___aux__1___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatBefore(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatBefore___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatAfter___aux__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatAfter___aux__1___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatAfter(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatAfter___boxed(lean_object*, lean_object*);
static const lean_ctor_object lp_model_Strip_folded___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* lp_model_Strip_folded___lam__0___closed__0 = (const lean_object*)&lp_model_Strip_folded___lam__0___closed__0_value;
static const lean_ctor_object lp_model_Strip_folded___lam__0___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1)),((lean_object*)&lp_model_Strip_folded___lam__0___closed__0_value)}};
static const lean_object* lp_model_Strip_folded___lam__0___closed__1 = (const lean_object*)&lp_model_Strip_folded___lam__0___closed__1_value;
static const lean_ctor_object lp_model_Strip_folded___lam__0___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(2) << 1) | 1)),((lean_object*)&lp_model_Strip_folded___lam__0___closed__1_value)}};
static const lean_object* lp_model_Strip_folded___lam__0___closed__2 = (const lean_object*)&lp_model_Strip_folded___lam__0___closed__2_value;
LEAN_EXPORT uint8_t lp_model_Strip_folded___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_folded___lam__0___boxed(lean_object*, lean_object*);
static const lean_closure_object lp_model_Strip_folded___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)lp_model_Strip_folded___lam__0___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* lp_model_Strip_folded___closed__0 = (const lean_object*)&lp_model_Strip_folded___closed__0_value;
LEAN_EXPORT lean_object* lp_model_Strip_folded;
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatFolded___aux__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatFolded___aux__1___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatFolded(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatFolded___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx___redArg(lean_object* v_x_1_){
_start:
{
if (lean_obj_tag(v_x_1_) == 0)
{
lean_object* v___x_2_; 
v___x_2_ = lean_unsigned_to_nat(0u);
return v___x_2_;
}
else
{
lean_object* v___x_3_; 
v___x_3_ = lean_unsigned_to_nat(1u);
return v___x_3_;
}
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx___redArg___boxed(lean_object* v_x_4_){
_start:
{
lean_object* v_res_5_; 
v_res_5_ = lp_model_State_Piece_ctorIdx___redArg(v_x_4_);
lean_dec_ref(v_x_4_);
return v_res_5_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx(lean_object* v_F_6_, lean_object* v_A_7_, lean_object* v_x_8_){
_start:
{
lean_object* v___x_9_; 
v___x_9_ = lp_model_State_Piece_ctorIdx___redArg(v_x_8_);
return v___x_9_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorIdx___boxed(lean_object* v_F_10_, lean_object* v_A_11_, lean_object* v_x_12_){
_start:
{
lean_object* v_res_13_; 
v_res_13_ = lp_model_State_Piece_ctorIdx(v_F_10_, v_A_11_, v_x_12_);
lean_dec_ref(v_x_12_);
lean_dec(v_A_11_);
return v_res_13_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorElim___redArg(lean_object* v_t_14_, lean_object* v_k_15_){
_start:
{
if (lean_obj_tag(v_t_14_) == 0)
{
lean_object* v_B_16_; lean_object* v___x_17_; 
v_B_16_ = lean_ctor_get(v_t_14_, 0);
lean_inc(v_B_16_);
lean_dec_ref(v_t_14_);
v___x_17_ = lean_apply_2(v_k_15_, v_B_16_, lean_box(0));
return v___x_17_;
}
else
{
uint8_t v_i_18_; lean_object* v___x_19_; lean_object* v___x_20_; 
v_i_18_ = lean_ctor_get_uint8(v_t_14_, 0);
lean_dec_ref(v_t_14_);
v___x_19_ = lean_box(v_i_18_);
v___x_20_ = lean_apply_1(v_k_15_, v___x_19_);
return v___x_20_;
}
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorElim(lean_object* v_F_21_, lean_object* v_A_22_, lean_object* v_motive_23_, lean_object* v_ctorIdx_24_, lean_object* v_t_25_, lean_object* v_h_26_, lean_object* v_k_27_){
_start:
{
lean_object* v___x_28_; 
v___x_28_ = lp_model_State_Piece_ctorElim___redArg(v_t_25_, v_k_27_);
return v___x_28_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_ctorElim___boxed(lean_object* v_F_29_, lean_object* v_A_30_, lean_object* v_motive_31_, lean_object* v_ctorIdx_32_, lean_object* v_t_33_, lean_object* v_h_34_, lean_object* v_k_35_){
_start:
{
lean_object* v_res_36_; 
v_res_36_ = lp_model_State_Piece_ctorElim(v_F_29_, v_A_30_, v_motive_31_, v_ctorIdx_32_, v_t_33_, v_h_34_, v_k_35_);
lean_dec(v_ctorIdx_32_);
lean_dec(v_A_30_);
return v_res_36_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_old_elim___redArg(lean_object* v_t_37_, lean_object* v_old_38_){
_start:
{
lean_object* v___x_39_; 
v___x_39_ = lp_model_State_Piece_ctorElim___redArg(v_t_37_, v_old_38_);
return v___x_39_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_old_elim(lean_object* v_F_40_, lean_object* v_A_41_, lean_object* v_motive_42_, lean_object* v_t_43_, lean_object* v_h_44_, lean_object* v_old_45_){
_start:
{
lean_object* v___x_46_; 
v___x_46_ = lp_model_State_Piece_ctorElim___redArg(v_t_43_, v_old_45_);
return v___x_46_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_old_elim___boxed(lean_object* v_F_47_, lean_object* v_A_48_, lean_object* v_motive_49_, lean_object* v_t_50_, lean_object* v_h_51_, lean_object* v_old_52_){
_start:
{
lean_object* v_res_53_; 
v_res_53_ = lp_model_State_Piece_old_elim(v_F_47_, v_A_48_, v_motive_49_, v_t_50_, v_h_51_, v_old_52_);
lean_dec(v_A_48_);
return v_res_53_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_new_elim___redArg(lean_object* v_t_54_, lean_object* v_new_55_){
_start:
{
lean_object* v___x_56_; 
v___x_56_ = lp_model_State_Piece_ctorElim___redArg(v_t_54_, v_new_55_);
return v___x_56_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_new_elim(lean_object* v_F_57_, lean_object* v_A_58_, lean_object* v_motive_59_, lean_object* v_t_60_, lean_object* v_h_61_, lean_object* v_new_62_){
_start:
{
lean_object* v___x_63_; 
v___x_63_ = lp_model_State_Piece_ctorElim___redArg(v_t_60_, v_new_62_);
return v___x_63_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_new_elim___boxed(lean_object* v_F_64_, lean_object* v_A_65_, lean_object* v_motive_66_, lean_object* v_t_67_, lean_object* v_h_68_, lean_object* v_new_69_){
_start:
{
lean_object* v_res_70_; 
v_res_70_ = lp_model_State_Piece_new_elim(v_F_64_, v_A_65_, v_motive_66_, v_t_67_, v_h_68_, v_new_69_);
lean_dec(v_A_65_);
return v_res_70_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_parent___redArg(lean_object* v_A_71_, lean_object* v_x_72_){
_start:
{
if (lean_obj_tag(v_x_72_) == 0)
{
lean_object* v_B_73_; 
v_B_73_ = lean_ctor_get(v_x_72_, 0);
lean_inc(v_B_73_);
return v_B_73_;
}
else
{
lean_inc(v_A_71_);
return v_A_71_;
}
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_parent___redArg___boxed(lean_object* v_A_74_, lean_object* v_x_75_){
_start:
{
lean_object* v_res_76_; 
v_res_76_ = lp_model_State_Piece_parent___redArg(v_A_74_, v_x_75_);
lean_dec_ref(v_x_75_);
lean_dec(v_A_74_);
return v_res_76_;
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_parent(lean_object* v_F_77_, lean_object* v_A_78_, lean_object* v_x_79_){
_start:
{
if (lean_obj_tag(v_x_79_) == 0)
{
lean_object* v_B_80_; 
v_B_80_ = lean_ctor_get(v_x_79_, 0);
lean_inc(v_B_80_);
return v_B_80_;
}
else
{
lean_inc(v_A_78_);
return v_A_78_;
}
}
}
LEAN_EXPORT lean_object* lp_model_State_Piece_parent___boxed(lean_object* v_F_81_, lean_object* v_A_82_, lean_object* v_x_83_){
_start:
{
lean_object* v_res_84_; 
v_res_84_ = lp_model_State_Piece_parent(v_F_81_, v_A_82_, v_x_83_);
lean_dec_ref(v_x_83_);
lean_dec(v_A_82_);
return v_res_84_;
}
}
LEAN_EXPORT lean_object* lp_model_State_split___redArg___lam__0(lean_object* v_S_85_, lean_object* v_A_86_, lean_object* v_a_87_, lean_object* v___y_88_){
_start:
{
if (lean_obj_tag(v_a_87_) == 0)
{
lean_object* v_iso_89_; lean_object* v_B_90_; lean_object* v___x_91_; 
lean_dec(v_A_86_);
v_iso_89_ = lean_ctor_get(v_S_85_, 0);
lean_inc(v_iso_89_);
lean_dec_ref(v_S_85_);
v_B_90_ = lean_ctor_get(v_a_87_, 0);
lean_inc(v_B_90_);
lean_dec_ref(v_a_87_);
v___x_91_ = lean_apply_2(v_iso_89_, v_B_90_, v___y_88_);
return v___x_91_;
}
else
{
lean_object* v_iso_92_; lean_object* v___x_93_; 
lean_dec_ref(v_a_87_);
v_iso_92_ = lean_ctor_get(v_S_85_, 0);
lean_inc(v_iso_92_);
lean_dec_ref(v_S_85_);
v___x_93_ = lean_apply_2(v_iso_92_, v_A_86_, v___y_88_);
return v___x_93_;
}
}
}
LEAN_EXPORT uint8_t lp_model_State_split___redArg___lam__1(lean_object* v_S_94_, lean_object* v_A_95_, lean_object* v_a_96_, lean_object* v_b_97_){
_start:
{
lean_object* v_lam_98_; lean_object* v___y_100_; 
v_lam_98_ = lean_ctor_get(v_S_94_, 1);
lean_inc_ref(v_lam_98_);
lean_dec_ref(v_S_94_);
if (lean_obj_tag(v_a_96_) == 0)
{
lean_object* v_B_106_; 
v_B_106_ = lean_ctor_get(v_a_96_, 0);
lean_inc(v_B_106_);
lean_dec_ref(v_a_96_);
v___y_100_ = v_B_106_;
goto v___jp_99_;
}
else
{
lean_dec_ref(v_a_96_);
lean_inc(v_A_95_);
v___y_100_ = v_A_95_;
goto v___jp_99_;
}
v___jp_99_:
{
if (lean_obj_tag(v_b_97_) == 0)
{
lean_object* v_B_101_; lean_object* v___x_102_; uint8_t v___x_103_; 
lean_dec(v_A_95_);
v_B_101_ = lean_ctor_get(v_b_97_, 0);
lean_inc(v_B_101_);
lean_dec_ref(v_b_97_);
v___x_102_ = lean_apply_2(v_lam_98_, v___y_100_, v_B_101_);
v___x_103_ = lean_unbox(v___x_102_);
return v___x_103_;
}
else
{
lean_object* v___x_104_; uint8_t v___x_105_; 
lean_dec_ref(v_b_97_);
v___x_104_ = lean_apply_2(v_lam_98_, v___y_100_, v_A_95_);
v___x_105_ = lean_unbox(v___x_104_);
return v___x_105_;
}
}
}
}
LEAN_EXPORT lean_object* lp_model_State_split___redArg___lam__1___boxed(lean_object* v_S_107_, lean_object* v_A_108_, lean_object* v_a_109_, lean_object* v_b_110_){
_start:
{
uint8_t v_res_111_; lean_object* v_r_112_; 
v_res_111_ = lp_model_State_split___redArg___lam__1(v_S_107_, v_A_108_, v_a_109_, v_b_110_);
v_r_112_ = lean_box(v_res_111_);
return v_r_112_;
}
}
LEAN_EXPORT lean_object* lp_model_State_split___redArg(lean_object* v_S_113_, lean_object* v_A_114_){
_start:
{
lean_object* v___f_115_; lean_object* v___f_116_; lean_object* v___x_117_; 
lean_inc(v_A_114_);
lean_inc_ref(v_S_113_);
v___f_115_ = lean_alloc_closure((void*)(lp_model_State_split___redArg___lam__0), 4, 2);
lean_closure_set(v___f_115_, 0, v_S_113_);
lean_closure_set(v___f_115_, 1, v_A_114_);
v___f_116_ = lean_alloc_closure((void*)(lp_model_State_split___redArg___lam__1___boxed), 4, 2);
lean_closure_set(v___f_116_, 0, v_S_113_);
lean_closure_set(v___f_116_, 1, v_A_114_);
v___x_117_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_117_, 0, v___f_115_);
lean_ctor_set(v___x_117_, 1, v___f_116_);
return v___x_117_;
}
}
LEAN_EXPORT lean_object* lp_model_State_split(lean_object* v_G_118_, lean_object* v_F_119_, lean_object* v_S_120_, lean_object* v_A_121_, lean_object* v_K_122_){
_start:
{
lean_object* v___x_123_; 
v___x_123_ = lp_model_State_split___redArg(v_S_120_, v_A_121_);
return v___x_123_;
}
}
LEAN_EXPORT lean_object* lp_model_State_split___boxed(lean_object* v_G_124_, lean_object* v_F_125_, lean_object* v_S_126_, lean_object* v_A_127_, lean_object* v_K_128_){
_start:
{
lean_object* v_res_129_; 
v_res_129_ = lp_model_State_split(v_G_124_, v_F_125_, v_S_126_, v_A_127_, v_K_128_);
lean_dec_ref(v_G_124_);
return v_res_129_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_frame___lam__0(lean_object* v_q_130_){
_start:
{
lean_object* v_snd_131_; uint8_t v___x_132_; 
v_snd_131_ = lean_ctor_get(v_q_130_, 1);
v___x_132_ = lean_unbox(v_snd_131_);
if (v___x_132_ == 0)
{
lean_object* v_fst_133_; lean_object* v___x_135_; uint8_t v_isShared_136_; uint8_t v_isSharedCheck_142_; 
v_fst_133_ = lean_ctor_get(v_q_130_, 0);
v_isSharedCheck_142_ = !lean_is_exclusive(v_q_130_);
if (v_isSharedCheck_142_ == 0)
{
lean_object* v_unused_143_; 
v_unused_143_ = lean_ctor_get(v_q_130_, 1);
lean_dec(v_unused_143_);
v___x_135_ = v_q_130_;
v_isShared_136_ = v_isSharedCheck_142_;
goto v_resetjp_134_;
}
else
{
lean_inc(v_fst_133_);
lean_dec(v_q_130_);
v___x_135_ = lean_box(0);
v_isShared_136_ = v_isSharedCheck_142_;
goto v_resetjp_134_;
}
v_resetjp_134_:
{
uint8_t v___x_137_; lean_object* v___x_138_; lean_object* v___x_140_; 
v___x_137_ = 1;
v___x_138_ = lean_box(v___x_137_);
if (v_isShared_136_ == 0)
{
lean_ctor_set(v___x_135_, 1, v___x_138_);
v___x_140_ = v___x_135_;
goto v_reusejp_139_;
}
else
{
lean_object* v_reuseFailAlloc_141_; 
v_reuseFailAlloc_141_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_141_, 0, v_fst_133_);
lean_ctor_set(v_reuseFailAlloc_141_, 1, v___x_138_);
v___x_140_ = v_reuseFailAlloc_141_;
goto v_reusejp_139_;
}
v_reusejp_139_:
{
return v___x_140_;
}
}
}
else
{
lean_object* v_fst_144_; lean_object* v___x_146_; uint8_t v_isShared_147_; uint8_t v_isSharedCheck_153_; 
v_fst_144_ = lean_ctor_get(v_q_130_, 0);
v_isSharedCheck_153_ = !lean_is_exclusive(v_q_130_);
if (v_isSharedCheck_153_ == 0)
{
lean_object* v_unused_154_; 
v_unused_154_ = lean_ctor_get(v_q_130_, 1);
lean_dec(v_unused_154_);
v___x_146_ = v_q_130_;
v_isShared_147_ = v_isSharedCheck_153_;
goto v_resetjp_145_;
}
else
{
lean_inc(v_fst_144_);
lean_dec(v_q_130_);
v___x_146_ = lean_box(0);
v_isShared_147_ = v_isSharedCheck_153_;
goto v_resetjp_145_;
}
v_resetjp_145_:
{
uint8_t v___x_148_; lean_object* v___x_149_; lean_object* v___x_151_; 
v___x_148_ = 0;
v___x_149_ = lean_box(v___x_148_);
if (v_isShared_147_ == 0)
{
lean_ctor_set(v___x_146_, 1, v___x_149_);
v___x_151_ = v___x_146_;
goto v_reusejp_150_;
}
else
{
lean_object* v_reuseFailAlloc_152_; 
v_reuseFailAlloc_152_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_152_, 0, v_fst_144_);
lean_ctor_set(v_reuseFailAlloc_152_, 1, v___x_149_);
v___x_151_ = v_reuseFailAlloc_152_;
goto v_reusejp_150_;
}
v_reusejp_150_:
{
return v___x_151_;
}
}
}
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableInside(lean_object* v_lo_159_, lean_object* v_hi_160_, lean_object* v_q_161_){
_start:
{
lean_object* v_snd_162_; uint8_t v___x_163_; 
v_snd_162_ = lean_ctor_get(v_q_161_, 1);
v___x_163_ = lean_unbox(v_snd_162_);
if (v___x_163_ == 0)
{
lean_object* v_fst_164_; uint8_t v___x_165_; 
v_fst_164_ = lean_ctor_get(v_q_161_, 0);
v___x_165_ = lean_nat_dec_lt(v_lo_159_, v_fst_164_);
if (v___x_165_ == 0)
{
return v___x_165_;
}
else
{
uint8_t v___x_166_; 
v___x_166_ = lean_nat_dec_le(v_fst_164_, v_hi_160_);
return v___x_166_;
}
}
else
{
lean_object* v_fst_167_; uint8_t v___x_168_; 
v_fst_167_ = lean_ctor_get(v_q_161_, 0);
v___x_168_ = lean_nat_dec_le(v_lo_159_, v_fst_167_);
if (v___x_168_ == 0)
{
return v___x_168_;
}
else
{
uint8_t v___x_169_; 
v___x_169_ = lean_nat_dec_lt(v_fst_167_, v_hi_160_);
return v___x_169_;
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableInside___boxed(lean_object* v_lo_170_, lean_object* v_hi_171_, lean_object* v_q_172_){
_start:
{
uint8_t v_res_173_; lean_object* v_r_174_; 
v_res_173_ = lp_model_Strip_instDecidableInside(v_lo_170_, v_hi_171_, v_q_172_);
lean_dec_ref(v_q_172_);
lean_dec(v_hi_171_);
lean_dec(v_lo_170_);
v_r_174_ = lean_box(v_res_173_);
return v_r_174_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__0(void){
_start:
{
lean_object* v___x_175_; lean_object* v___x_176_; lean_object* v___x_177_; 
v___x_175_ = lean_unsigned_to_nat(3u);
v___x_176_ = lean_unsigned_to_nat(0u);
v___x_177_ = lean_nat_mod(v___x_176_, v___x_175_);
return v___x_177_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__1(void){
_start:
{
lean_object* v___x_178_; lean_object* v___x_179_; lean_object* v___x_180_; 
v___x_178_ = lean_unsigned_to_nat(3u);
v___x_179_ = lean_unsigned_to_nat(1u);
v___x_180_ = lean_nat_mod(v___x_179_, v___x_178_);
return v___x_180_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__2(void){
_start:
{
lean_object* v___x_181_; lean_object* v___x_182_; lean_object* v___x_183_; 
v___x_181_ = lean_unsigned_to_nat(3u);
v___x_182_ = lean_unsigned_to_nat(2u);
v___x_183_ = lean_nat_mod(v___x_182_, v___x_181_);
return v___x_183_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__3(void){
_start:
{
lean_object* v___x_184_; lean_object* v___x_185_; lean_object* v___x_186_; 
v___x_184_ = lean_box(0);
v___x_185_ = lean_obj_once(&lp_model_Strip_par___closed__2, &lp_model_Strip_par___closed__2_once, _init_lp_model_Strip_par___closed__2);
v___x_186_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_186_, 0, v___x_185_);
lean_ctor_set(v___x_186_, 1, v___x_184_);
return v___x_186_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__4(void){
_start:
{
lean_object* v___x_187_; lean_object* v___x_188_; lean_object* v___x_189_; 
v___x_187_ = lean_obj_once(&lp_model_Strip_par___closed__3, &lp_model_Strip_par___closed__3_once, _init_lp_model_Strip_par___closed__3);
v___x_188_ = lean_obj_once(&lp_model_Strip_par___closed__2, &lp_model_Strip_par___closed__2_once, _init_lp_model_Strip_par___closed__2);
v___x_189_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_189_, 0, v___x_188_);
lean_ctor_set(v___x_189_, 1, v___x_187_);
return v___x_189_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__5(void){
_start:
{
lean_object* v___x_190_; lean_object* v___x_191_; lean_object* v___x_192_; 
v___x_190_ = lean_obj_once(&lp_model_Strip_par___closed__4, &lp_model_Strip_par___closed__4_once, _init_lp_model_Strip_par___closed__4);
v___x_191_ = lean_obj_once(&lp_model_Strip_par___closed__1, &lp_model_Strip_par___closed__1_once, _init_lp_model_Strip_par___closed__1);
v___x_192_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_192_, 0, v___x_191_);
lean_ctor_set(v___x_192_, 1, v___x_190_);
return v___x_192_;
}
}
static lean_object* _init_lp_model_Strip_par___closed__6(void){
_start:
{
lean_object* v___x_193_; lean_object* v___x_194_; lean_object* v___x_195_; 
v___x_193_ = lean_obj_once(&lp_model_Strip_par___closed__5, &lp_model_Strip_par___closed__5_once, _init_lp_model_Strip_par___closed__5);
v___x_194_ = lean_obj_once(&lp_model_Strip_par___closed__0, &lp_model_Strip_par___closed__0_once, _init_lp_model_Strip_par___closed__0);
v___x_195_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_195_, 0, v___x_194_);
lean_ctor_set(v___x_195_, 1, v___x_193_);
return v___x_195_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_par(lean_object* v_a_196_){
_start:
{
lean_object* v___x_197_; lean_object* v___x_198_; 
v___x_197_ = lean_obj_once(&lp_model_Strip_par___closed__6, &lp_model_Strip_par___closed__6_once, _init_lp_model_Strip_par___closed__6);
v___x_198_ = l_List_get___redArg(v___x_197_, v_a_196_);
return v___x_198_;
}
}
static lean_object* _init_lp_model_Strip_move___closed__0(void){
_start:
{
lean_object* v___x_199_; lean_object* v___x_200_; lean_object* v___x_201_; 
v___x_199_ = lean_unsigned_to_nat(5u);
v___x_200_ = lean_unsigned_to_nat(2u);
v___x_201_ = lean_nat_mod(v___x_200_, v___x_199_);
return v___x_201_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_move(lean_object* v_A_202_, lean_object* v_q_203_){
_start:
{
lean_object* v_zero_204_; uint8_t v_isZero_205_; 
v_zero_204_ = lean_unsigned_to_nat(0u);
v_isZero_205_ = lean_nat_dec_eq(v_A_202_, v_zero_204_);
if (v_isZero_205_ == 1)
{
return v_q_203_;
}
else
{
lean_object* v_one_206_; lean_object* v_n_207_; uint8_t v_isZero_208_; 
v_one_206_ = lean_unsigned_to_nat(1u);
v_n_207_ = lean_nat_sub(v_A_202_, v_one_206_);
v_isZero_208_ = lean_nat_dec_eq(v_n_207_, v_zero_204_);
if (v_isZero_208_ == 1)
{
lean_object* v_fst_209_; lean_object* v_snd_210_; lean_object* v___x_212_; uint8_t v_isShared_213_; uint8_t v_isSharedCheck_226_; 
lean_dec(v_n_207_);
v_fst_209_ = lean_ctor_get(v_q_203_, 0);
v_snd_210_ = lean_ctor_get(v_q_203_, 1);
v_isSharedCheck_226_ = !lean_is_exclusive(v_q_203_);
if (v_isSharedCheck_226_ == 0)
{
v___x_212_ = v_q_203_;
v_isShared_213_ = v_isSharedCheck_226_;
goto v_resetjp_211_;
}
else
{
lean_inc(v_snd_210_);
lean_inc(v_fst_209_);
lean_dec(v_q_203_);
v___x_212_ = lean_box(0);
v_isShared_213_ = v_isSharedCheck_226_;
goto v_resetjp_211_;
}
v_resetjp_211_:
{
lean_object* v___x_214_; lean_object* v___x_215_; lean_object* v___x_216_; uint8_t v___x_217_; 
v___x_214_ = lean_unsigned_to_nat(5u);
v___x_215_ = lean_obj_once(&lp_model_Strip_move___closed__0, &lp_model_Strip_move___closed__0_once, _init_lp_model_Strip_move___closed__0);
v___x_216_ = l_Fin_sub(v___x_214_, v___x_215_, v_fst_209_);
lean_dec(v_fst_209_);
v___x_217_ = lean_unbox(v_snd_210_);
lean_dec(v_snd_210_);
if (v___x_217_ == 0)
{
lean_object* v___x_218_; lean_object* v___x_220_; 
v___x_218_ = lean_box(v_isZero_208_);
if (v_isShared_213_ == 0)
{
lean_ctor_set(v___x_212_, 1, v___x_218_);
lean_ctor_set(v___x_212_, 0, v___x_216_);
v___x_220_ = v___x_212_;
goto v_reusejp_219_;
}
else
{
lean_object* v_reuseFailAlloc_221_; 
v_reuseFailAlloc_221_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_221_, 0, v___x_216_);
lean_ctor_set(v_reuseFailAlloc_221_, 1, v___x_218_);
v___x_220_ = v_reuseFailAlloc_221_;
goto v_reusejp_219_;
}
v_reusejp_219_:
{
return v___x_220_;
}
}
else
{
lean_object* v___x_222_; lean_object* v___x_224_; 
v___x_222_ = lean_box(v_isZero_205_);
if (v_isShared_213_ == 0)
{
lean_ctor_set(v___x_212_, 1, v___x_222_);
lean_ctor_set(v___x_212_, 0, v___x_216_);
v___x_224_ = v___x_212_;
goto v_reusejp_223_;
}
else
{
lean_object* v_reuseFailAlloc_225_; 
v_reuseFailAlloc_225_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_225_, 0, v___x_216_);
lean_ctor_set(v_reuseFailAlloc_225_, 1, v___x_222_);
v___x_224_ = v_reuseFailAlloc_225_;
goto v_reusejp_223_;
}
v_reusejp_223_:
{
return v___x_224_;
}
}
}
}
else
{
lean_object* v_n_227_; uint8_t v_isZero_228_; lean_object* v_fst_229_; lean_object* v_snd_230_; lean_object* v___x_232_; uint8_t v_isShared_233_; uint8_t v_isSharedCheck_240_; 
v_n_227_ = lean_nat_sub(v_n_207_, v_one_206_);
lean_dec(v_n_207_);
v_isZero_228_ = lean_nat_dec_eq(v_n_227_, v_zero_204_);
lean_dec(v_n_227_);
v_fst_229_ = lean_ctor_get(v_q_203_, 0);
v_snd_230_ = lean_ctor_get(v_q_203_, 1);
v_isSharedCheck_240_ = !lean_is_exclusive(v_q_203_);
if (v_isSharedCheck_240_ == 0)
{
v___x_232_ = v_q_203_;
v_isShared_233_ = v_isSharedCheck_240_;
goto v_resetjp_231_;
}
else
{
lean_inc(v_snd_230_);
lean_inc(v_fst_229_);
lean_dec(v_q_203_);
v___x_232_ = lean_box(0);
v_isShared_233_ = v_isSharedCheck_240_;
goto v_resetjp_231_;
}
v_resetjp_231_:
{
lean_object* v___x_234_; lean_object* v___x_235_; lean_object* v___x_236_; lean_object* v___x_238_; 
v___x_234_ = lean_unsigned_to_nat(5u);
v___x_235_ = lean_obj_once(&lp_model_Strip_move___closed__0, &lp_model_Strip_move___closed__0_once, _init_lp_model_Strip_move___closed__0);
v___x_236_ = l_Fin_sub(v___x_234_, v_fst_229_, v___x_235_);
lean_dec(v_fst_229_);
if (v_isShared_233_ == 0)
{
lean_ctor_set(v___x_232_, 0, v___x_236_);
v___x_238_ = v___x_232_;
goto v_reusejp_237_;
}
else
{
lean_object* v_reuseFailAlloc_239_; 
v_reuseFailAlloc_239_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_239_, 0, v___x_236_);
lean_ctor_set(v_reuseFailAlloc_239_, 1, v_snd_230_);
v___x_238_ = v_reuseFailAlloc_239_;
goto v_reusejp_237_;
}
v_reusejp_237_:
{
return v___x_238_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_move___boxed(lean_object* v_A_241_, lean_object* v_q_242_){
_start:
{
lean_object* v_res_243_; 
v_res_243_ = lp_model_Strip_move(v_A_241_, v_q_242_);
lean_dec(v_A_241_);
return v_res_243_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_height(lean_object* v_A_253_){
_start:
{
lean_object* v___x_254_; lean_object* v___x_255_; 
v___x_254_ = ((lean_object*)(lp_model_Strip_height___closed__2));
v___x_255_ = l_List_get___redArg(v___x_254_, v_A_253_);
return v___x_255_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableWhole(lean_object* v_A_274_, lean_object* v_q_275_){
_start:
{
lean_object* v___x_276_; lean_object* v___x_277_; lean_object* v___x_278_; lean_object* v___x_279_; uint8_t v___x_280_; 
v___x_276_ = ((lean_object*)(lp_model_Strip_instDecidableWhole___closed__2));
lean_inc(v_A_274_);
v___x_277_ = l_List_get___redArg(v___x_276_, v_A_274_);
v___x_278_ = ((lean_object*)(lp_model_Strip_instDecidableWhole___closed__5));
v___x_279_ = l_List_get___redArg(v___x_278_, v_A_274_);
v___x_280_ = lp_model_Strip_instDecidableInside(v___x_277_, v___x_279_, v_q_275_);
lean_dec(v___x_279_);
lean_dec(v___x_277_);
return v___x_280_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableWhole___boxed(lean_object* v_A_281_, lean_object* v_q_282_){
_start:
{
uint8_t v_res_283_; lean_object* v_r_284_; 
v_res_283_ = lp_model_Strip_instDecidableWhole(v_A_281_, v_q_282_);
lean_dec_ref(v_q_282_);
v_r_284_ = lean_box(v_res_283_);
return v_r_284_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableCut(lean_object* v_A_306_, lean_object* v_q_307_){
_start:
{
lean_object* v___x_308_; lean_object* v___x_309_; lean_object* v___x_310_; lean_object* v___x_311_; uint8_t v___x_312_; 
v___x_308_ = ((lean_object*)(lp_model_Strip_instDecidableCut___closed__3));
lean_inc(v_A_306_);
v___x_309_ = l_List_get___redArg(v___x_308_, v_A_306_);
v___x_310_ = ((lean_object*)(lp_model_Strip_instDecidableCut___closed__6));
v___x_311_ = l_List_get___redArg(v___x_310_, v_A_306_);
v___x_312_ = lp_model_Strip_instDecidableInside(v___x_309_, v___x_311_, v_q_307_);
lean_dec(v___x_311_);
lean_dec(v___x_309_);
return v___x_312_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableCut___boxed(lean_object* v_A_313_, lean_object* v_q_314_){
_start:
{
uint8_t v_res_315_; lean_object* v_r_316_; 
v_res_315_ = lp_model_Strip_instDecidableCut(v_A_313_, v_q_314_);
lean_dec_ref(v_q_314_);
v_r_316_ = lean_box(v_res_315_);
return v_r_316_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__0(lean_object* v_a_317_, lean_object* v_inst_318_, uint8_t v_a_319_){
_start:
{
lean_object* v___x_320_; lean_object* v___x_321_; lean_object* v___x_322_; uint8_t v___x_323_; 
v___x_320_ = lean_box(v_a_319_);
v___x_321_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_321_, 0, v_a_317_);
lean_ctor_set(v___x_321_, 1, v___x_320_);
v___x_322_ = lean_apply_1(v_inst_318_, v___x_321_);
v___x_323_ = lean_unbox(v___x_322_);
return v___x_323_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__0___boxed(lean_object* v_a_324_, lean_object* v_inst_325_, lean_object* v_a_326_){
_start:
{
uint8_t v_a_boxed_327_; uint8_t v_res_328_; lean_object* v_r_329_; 
v_a_boxed_327_ = lean_unbox(v_a_326_);
v_res_328_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__0(v_a_324_, v_inst_325_, v_a_boxed_327_);
v_r_329_ = lean_box(v_res_328_);
return v_r_329_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__1(lean_object* v_inst_330_, lean_object* v_a_331_){
_start:
{
lean_object* v___f_332_; uint8_t v___x_333_; 
v___f_332_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__0___boxed), 3, 2);
lean_closure_set(v___f_332_, 0, v_a_331_);
lean_closure_set(v___f_332_, 1, v_inst_330_);
v___x_333_ = l_Bool_instDecidableForallOfDecidablePred___redArg(v___f_332_);
return v___x_333_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__1___boxed(lean_object* v_inst_334_, lean_object* v_a_335_){
_start:
{
uint8_t v_res_336_; lean_object* v_r_337_; 
v_res_336_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__1(v_inst_334_, v_a_335_);
v_r_337_ = lean_box(v_res_336_);
return v_r_337_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(lean_object* v_inst_338_){
_start:
{
lean_object* v___f_339_; lean_object* v___x_340_; uint8_t v___x_341_; 
v___f_339_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___lam__1___boxed), 2, 1);
lean_closure_set(v___f_339_, 0, v_inst_338_);
v___x_340_ = lean_unsigned_to_nat(5u);
v___x_341_ = l_Nat_decidableForallFin___redArg(v___x_340_, v___f_339_);
return v___x_341_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg___boxed(lean_object* v_inst_342_){
_start:
{
uint8_t v_res_343_; lean_object* v_r_344_; 
v_res_343_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v_inst_342_);
v_r_344_ = lean_box(v_res_343_);
return v_r_344_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableForallOfDecidablePredGerm(lean_object* v_p_345_, lean_object* v_inst_346_){
_start:
{
uint8_t v___x_347_; 
v___x_347_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v_inst_346_);
return v___x_347_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableForallOfDecidablePredGerm___boxed(lean_object* v_p_348_, lean_object* v_inst_349_){
_start:
{
uint8_t v_res_350_; lean_object* v_r_351_; 
v_res_350_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm(v_p_348_, v_inst_349_);
v_r_351_ = lean_box(v_res_350_);
return v_r_351_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___lam__0(lean_object* v_inst_352_, lean_object* v_a_353_){
_start:
{
uint8_t v___x_354_; lean_object* v___x_355_; lean_object* v___x_356_; lean_object* v___x_357_; uint8_t v___x_358_; 
v___x_354_ = 1;
v___x_355_ = lean_box(v___x_354_);
lean_inc(v_a_353_);
v___x_356_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_356_, 0, v_a_353_);
lean_ctor_set(v___x_356_, 1, v___x_355_);
lean_inc_ref(v_inst_352_);
v___x_357_ = lean_apply_1(v_inst_352_, v___x_356_);
v___x_358_ = lean_unbox(v___x_357_);
if (v___x_358_ == 0)
{
lean_object* v___x_359_; lean_object* v___x_360_; uint8_t v___x_361_; 
v___x_359_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_359_, 0, v_a_353_);
lean_ctor_set(v___x_359_, 1, v___x_357_);
v___x_360_ = lean_apply_1(v_inst_352_, v___x_359_);
v___x_361_ = lean_unbox(v___x_360_);
return v___x_361_;
}
else
{
uint8_t v___x_362_; 
lean_dec(v_a_353_);
lean_dec_ref(v_inst_352_);
v___x_362_ = lean_unbox(v___x_357_);
return v___x_362_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___lam__0___boxed(lean_object* v_inst_363_, lean_object* v_a_364_){
_start:
{
uint8_t v_res_365_; lean_object* v_r_366_; 
v_res_365_ = lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___lam__0(v_inst_363_, v_a_364_);
v_r_366_ = lean_box(v_res_365_);
return v_r_366_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg(lean_object* v_inst_367_){
_start:
{
lean_object* v___f_368_; lean_object* v___x_369_; uint8_t v___x_370_; 
v___f_368_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___lam__0___boxed), 2, 1);
lean_closure_set(v___f_368_, 0, v_inst_367_);
v___x_369_ = lean_unsigned_to_nat(5u);
v___x_370_ = l_Nat_decidableExistsFin___redArg(v___x_369_, v___f_368_);
return v___x_370_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg___boxed(lean_object* v_inst_371_){
_start:
{
uint8_t v_res_372_; lean_object* v_r_373_; 
v_res_372_ = lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg(v_inst_371_);
v_r_373_ = lean_box(v_res_372_);
return v_r_373_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableExistsGermOfDecidablePred(lean_object* v_p_374_, lean_object* v_inst_375_){
_start:
{
uint8_t v___x_376_; 
v___x_376_ = lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg(v_inst_375_);
return v___x_376_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableExistsGermOfDecidablePred___boxed(lean_object* v_p_377_, lean_object* v_inst_378_){
_start:
{
uint8_t v_res_379_; lean_object* v_r_380_; 
v_res_379_ = lp_model_Strip_instDecidableExistsGermOfDecidablePred(v_p_377_, v_inst_378_);
v_r_380_ = lean_box(v_res_379_);
return v_r_380_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_before___lam__0(lean_object* v_A_381_, lean_object* v_B_382_){
_start:
{
lean_object* v___x_383_; lean_object* v___x_384_; uint8_t v___x_385_; 
v___x_383_ = lp_model_Strip_height(v_B_382_);
v___x_384_ = lp_model_Strip_height(v_A_381_);
v___x_385_ = lean_nat_dec_lt(v___x_383_, v___x_384_);
lean_dec(v___x_384_);
lean_dec(v___x_383_);
return v___x_385_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_before___lam__0___boxed(lean_object* v_A_386_, lean_object* v_B_387_){
_start:
{
uint8_t v_res_388_; lean_object* v_r_389_; 
v_res_388_ = lp_model_Strip_before___lam__0(v_A_386_, v_B_387_);
v_r_389_ = lean_box(v_res_388_);
return v_r_389_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_after___lam__0(lean_object* v_a_396_, lean_object* v___y_397_){
_start:
{
lean_object* v___x_398_; lean_object* v___x_399_; 
v___x_398_ = lp_model_Strip_par(v_a_396_);
v___x_399_ = lp_model_Strip_move(v___x_398_, v___y_397_);
lean_dec(v___x_398_);
return v___x_399_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_after___lam__1(lean_object* v_a_400_, lean_object* v_b_401_){
_start:
{
lean_object* v___x_402_; lean_object* v___x_403_; lean_object* v___x_404_; lean_object* v___x_405_; uint8_t v___x_406_; 
v___x_402_ = lp_model_Strip_par(v_b_401_);
v___x_403_ = lp_model_Strip_height(v___x_402_);
v___x_404_ = lp_model_Strip_par(v_a_400_);
v___x_405_ = lp_model_Strip_height(v___x_404_);
v___x_406_ = lean_nat_dec_lt(v___x_403_, v___x_405_);
lean_dec(v___x_405_);
lean_dec(v___x_403_);
return v___x_406_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_after___lam__1___boxed(lean_object* v_a_407_, lean_object* v_b_408_){
_start:
{
uint8_t v_res_409_; lean_object* v_r_410_; 
v_res_409_ = lp_model_Strip_after___lam__1(v_a_407_, v_b_408_);
v_r_410_ = lean_box(v_res_409_);
return v_r_410_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsFin___redArg___lam__0(lean_object* v_inst_419_, lean_object* v_A_420_, lean_object* v_S_421_, lean_object* v_g_422_, lean_object* v_a_423_){
_start:
{
lean_object* v___x_424_; uint8_t v___x_425_; 
lean_inc_ref(v_a_423_);
lean_inc(v_A_420_);
v___x_424_ = lean_apply_2(v_inst_419_, v_A_420_, v_a_423_);
v___x_425_ = lean_unbox(v___x_424_);
if (v___x_425_ == 0)
{
uint8_t v___x_426_; 
lean_dec_ref(v_a_423_);
lean_dec_ref(v_g_422_);
lean_dec_ref(v_S_421_);
lean_dec(v_A_420_);
v___x_426_ = lean_unbox(v___x_424_);
return v___x_426_;
}
else
{
lean_object* v_iso_427_; lean_object* v___x_428_; lean_object* v___x_429_; lean_object* v___x_430_; uint8_t v___x_431_; 
v_iso_427_ = lean_ctor_get(v_S_421_, 0);
lean_inc(v_iso_427_);
lean_dec_ref(v_S_421_);
v___x_428_ = ((lean_object*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0));
v___x_429_ = lean_alloc_closure((void*)(l_instDecidableEqBool___boxed), 2, 0);
v___x_430_ = lean_apply_2(v_iso_427_, v_A_420_, v_a_423_);
v___x_431_ = l_instDecidableEqProd___redArg(v___x_428_, v___x_429_, v___x_430_, v_g_422_);
return v___x_431_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsFin___redArg___lam__0___boxed(lean_object* v_inst_432_, lean_object* v_A_433_, lean_object* v_S_434_, lean_object* v_g_435_, lean_object* v_a_436_){
_start:
{
uint8_t v_res_437_; lean_object* v_r_438_; 
v_res_437_ = lp_model_Strip_instDecidableFillsFin___redArg___lam__0(v_inst_432_, v_A_433_, v_S_434_, v_g_435_, v_a_436_);
v_r_438_ = lean_box(v_res_437_);
return v_r_438_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsFin___redArg(lean_object* v_S_439_, lean_object* v_inst_440_, lean_object* v_A_441_, lean_object* v_g_442_){
_start:
{
lean_object* v___f_443_; uint8_t v___x_444_; 
v___f_443_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___boxed), 5, 4);
lean_closure_set(v___f_443_, 0, v_inst_440_);
lean_closure_set(v___f_443_, 1, v_A_441_);
lean_closure_set(v___f_443_, 2, v_S_439_);
lean_closure_set(v___f_443_, 3, v_g_442_);
v___x_444_ = lp_model_Strip_instDecidableExistsGermOfDecidablePred___redArg(v___f_443_);
return v___x_444_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsFin___redArg___boxed(lean_object* v_S_445_, lean_object* v_inst_446_, lean_object* v_A_447_, lean_object* v_g_448_){
_start:
{
uint8_t v_res_449_; lean_object* v_r_450_; 
v_res_449_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_445_, v_inst_446_, v_A_447_, v_g_448_);
v_r_450_ = lean_box(v_res_449_);
return v_r_450_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsFin(lean_object* v_n_451_, lean_object* v_S_452_, lean_object* v_inst_453_, lean_object* v_A_454_, lean_object* v_g_455_){
_start:
{
uint8_t v___x_456_; 
v___x_456_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_452_, v_inst_453_, v_A_454_, v_g_455_);
return v___x_456_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsFin___boxed(lean_object* v_n_457_, lean_object* v_S_458_, lean_object* v_inst_459_, lean_object* v_A_460_, lean_object* v_g_461_){
_start:
{
uint8_t v_res_462_; lean_object* v_r_463_; 
v_res_462_ = lp_model_Strip_instDecidableFillsFin(v_n_457_, v_S_458_, v_inst_459_, v_A_460_, v_g_461_);
lean_dec(v_n_457_);
v_r_463_ = lean_box(v_res_462_);
return v_r_463_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsNbhdFin___redArg(lean_object* v_S_464_, lean_object* v_inst_465_, lean_object* v_A_466_, lean_object* v_g_467_){
_start:
{
uint8_t v___x_468_; 
lean_inc_ref(v_g_467_);
lean_inc(v_A_466_);
lean_inc_ref(v_inst_465_);
lean_inc_ref(v_S_464_);
v___x_468_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_464_, v_inst_465_, v_A_466_, v_g_467_);
if (v___x_468_ == 0)
{
lean_dec_ref(v_g_467_);
lean_dec(v_A_466_);
lean_dec_ref(v_inst_465_);
lean_dec_ref(v_S_464_);
return v___x_468_;
}
else
{
lean_object* v___x_469_; lean_object* v_oppT_470_; lean_object* v___x_471_; uint8_t v___x_472_; 
v___x_469_ = ((lean_object*)(lp_model_Strip_frame));
v_oppT_470_ = lean_ctor_get(v___x_469_, 1);
lean_inc(v_oppT_470_);
v___x_471_ = lean_apply_1(v_oppT_470_, v_g_467_);
v___x_472_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_464_, v_inst_465_, v_A_466_, v___x_471_);
return v___x_472_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsNbhdFin___redArg___boxed(lean_object* v_S_473_, lean_object* v_inst_474_, lean_object* v_A_475_, lean_object* v_g_476_){
_start:
{
uint8_t v_res_477_; lean_object* v_r_478_; 
v_res_477_ = lp_model_Strip_instDecidableFillsNbhdFin___redArg(v_S_473_, v_inst_474_, v_A_475_, v_g_476_);
v_r_478_ = lean_box(v_res_477_);
return v_r_478_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFillsNbhdFin(lean_object* v_n_479_, lean_object* v_S_480_, lean_object* v_inst_481_, lean_object* v_A_482_, lean_object* v_g_483_){
_start:
{
uint8_t v___x_484_; 
v___x_484_ = lp_model_Strip_instDecidableFillsNbhdFin___redArg(v_S_480_, v_inst_481_, v_A_482_, v_g_483_);
return v___x_484_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFillsNbhdFin___boxed(lean_object* v_n_485_, lean_object* v_S_486_, lean_object* v_inst_487_, lean_object* v_A_488_, lean_object* v_g_489_){
_start:
{
uint8_t v_res_490_; lean_object* v_r_491_; 
v_res_490_ = lp_model_Strip_instDecidableFillsNbhdFin(v_n_485_, v_S_486_, v_inst_487_, v_A_488_, v_g_489_);
lean_dec(v_n_485_);
v_r_491_ = lean_box(v_res_490_);
return v_r_491_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableHingeFin___redArg(lean_object* v_inst_492_, lean_object* v_A_493_, lean_object* v_B_494_, lean_object* v_q_495_){
_start:
{
uint8_t v___x_496_; 
v___x_496_ = lean_nat_dec_eq(v_A_493_, v_B_494_);
if (v___x_496_ == 0)
{
lean_object* v___x_497_; uint8_t v___x_498_; 
lean_inc_ref(v_inst_492_);
lean_inc_ref(v_q_495_);
v___x_497_ = lean_apply_2(v_inst_492_, v_A_493_, v_q_495_);
v___x_498_ = lean_unbox(v___x_497_);
if (v___x_498_ == 0)
{
uint8_t v___x_499_; 
lean_dec_ref(v_q_495_);
lean_dec(v_B_494_);
lean_dec_ref(v_inst_492_);
v___x_499_ = lean_unbox(v___x_497_);
return v___x_499_;
}
else
{
lean_object* v___x_500_; lean_object* v_oppP_501_; lean_object* v___x_502_; lean_object* v___x_503_; uint8_t v___x_504_; 
v___x_500_ = ((lean_object*)(lp_model_Strip_frame));
v_oppP_501_ = lean_ctor_get(v___x_500_, 0);
lean_inc(v_oppP_501_);
v___x_502_ = lean_apply_1(v_oppP_501_, v_q_495_);
v___x_503_ = lean_apply_2(v_inst_492_, v_B_494_, v___x_502_);
v___x_504_ = lean_unbox(v___x_503_);
return v___x_504_;
}
}
else
{
uint8_t v___x_505_; 
lean_dec_ref(v_q_495_);
lean_dec(v_B_494_);
lean_dec(v_A_493_);
lean_dec_ref(v_inst_492_);
v___x_505_ = 0;
return v___x_505_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableHingeFin___redArg___boxed(lean_object* v_inst_506_, lean_object* v_A_507_, lean_object* v_B_508_, lean_object* v_q_509_){
_start:
{
uint8_t v_res_510_; lean_object* v_r_511_; 
v_res_510_ = lp_model_Strip_instDecidableHingeFin___redArg(v_inst_506_, v_A_507_, v_B_508_, v_q_509_);
v_r_511_ = lean_box(v_res_510_);
return v_r_511_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableHingeFin(lean_object* v_n_512_, lean_object* v_S_513_, lean_object* v_inst_514_, lean_object* v_A_515_, lean_object* v_B_516_, lean_object* v_q_517_){
_start:
{
uint8_t v___x_518_; 
v___x_518_ = lp_model_Strip_instDecidableHingeFin___redArg(v_inst_514_, v_A_515_, v_B_516_, v_q_517_);
return v___x_518_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableHingeFin___boxed(lean_object* v_n_519_, lean_object* v_S_520_, lean_object* v_inst_521_, lean_object* v_A_522_, lean_object* v_B_523_, lean_object* v_q_524_){
_start:
{
uint8_t v_res_525_; lean_object* v_r_526_; 
v_res_525_ = lp_model_Strip_instDecidableHingeFin(v_n_519_, v_S_520_, v_inst_521_, v_A_522_, v_B_523_, v_q_524_);
lean_dec_ref(v_S_520_);
lean_dec(v_n_519_);
v_r_526_ = lean_box(v_res_525_);
return v_r_526_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFlatHingeFin___redArg___lam__0(lean_object* v_S_527_, lean_object* v_A_528_, lean_object* v_B_529_, lean_object* v_a_530_){
_start:
{
lean_object* v_iso_531_; lean_object* v___x_532_; lean_object* v___x_533_; lean_object* v___x_534_; lean_object* v___x_535_; uint8_t v___x_536_; 
v_iso_531_ = lean_ctor_get(v_S_527_, 0);
lean_inc_n(v_iso_531_, 2);
lean_dec_ref(v_S_527_);
v___x_532_ = ((lean_object*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0));
v___x_533_ = lean_alloc_closure((void*)(l_instDecidableEqBool___boxed), 2, 0);
lean_inc_ref(v_a_530_);
v___x_534_ = lean_apply_2(v_iso_531_, v_A_528_, v_a_530_);
v___x_535_ = lean_apply_2(v_iso_531_, v_B_529_, v_a_530_);
v___x_536_ = l_instDecidableEqProd___redArg(v___x_532_, v___x_533_, v___x_534_, v___x_535_);
return v___x_536_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFlatHingeFin___redArg___lam__0___boxed(lean_object* v_S_537_, lean_object* v_A_538_, lean_object* v_B_539_, lean_object* v_a_540_){
_start:
{
uint8_t v_res_541_; lean_object* v_r_542_; 
v_res_541_ = lp_model_Strip_instDecidableFlatHingeFin___redArg___lam__0(v_S_537_, v_A_538_, v_B_539_, v_a_540_);
v_r_542_ = lean_box(v_res_541_);
return v_r_542_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFlatHingeFin___redArg(lean_object* v_S_543_, lean_object* v_inst_544_, lean_object* v_A_545_, lean_object* v_B_546_, lean_object* v_q_547_){
_start:
{
uint8_t v___x_548_; 
lean_inc(v_B_546_);
lean_inc(v_A_545_);
v___x_548_ = lp_model_Strip_instDecidableHingeFin___redArg(v_inst_544_, v_A_545_, v_B_546_, v_q_547_);
if (v___x_548_ == 0)
{
lean_dec(v_B_546_);
lean_dec(v_A_545_);
lean_dec_ref(v_S_543_);
return v___x_548_;
}
else
{
lean_object* v___f_549_; uint8_t v___x_550_; 
v___f_549_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableFlatHingeFin___redArg___lam__0___boxed), 4, 3);
lean_closure_set(v___f_549_, 0, v_S_543_);
lean_closure_set(v___f_549_, 1, v_A_545_);
lean_closure_set(v___f_549_, 2, v_B_546_);
v___x_550_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_549_);
return v___x_550_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFlatHingeFin___redArg___boxed(lean_object* v_S_551_, lean_object* v_inst_552_, lean_object* v_A_553_, lean_object* v_B_554_, lean_object* v_q_555_){
_start:
{
uint8_t v_res_556_; lean_object* v_r_557_; 
v_res_556_ = lp_model_Strip_instDecidableFlatHingeFin___redArg(v_S_551_, v_inst_552_, v_A_553_, v_B_554_, v_q_555_);
v_r_557_ = lean_box(v_res_556_);
return v_r_557_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFlatHingeFin(lean_object* v_n_558_, lean_object* v_S_559_, lean_object* v_inst_560_, lean_object* v_A_561_, lean_object* v_B_562_, lean_object* v_q_563_){
_start:
{
uint8_t v___x_564_; 
v___x_564_ = lp_model_Strip_instDecidableFlatHingeFin___redArg(v_S_559_, v_inst_560_, v_A_561_, v_B_562_, v_q_563_);
return v___x_564_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFlatHingeFin___boxed(lean_object* v_n_565_, lean_object* v_S_566_, lean_object* v_inst_567_, lean_object* v_A_568_, lean_object* v_B_569_, lean_object* v_q_570_){
_start:
{
uint8_t v_res_571_; lean_object* v_r_572_; 
v_res_571_ = lp_model_Strip_instDecidableFlatHingeFin(v_n_565_, v_S_566_, v_inst_567_, v_A_568_, v_B_569_, v_q_570_);
lean_dec(v_n_565_);
v_r_572_ = lean_box(v_res_571_);
return v_r_572_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFoldedHingeFin___redArg(lean_object* v_S_573_, lean_object* v_inst_574_, lean_object* v_A_575_, lean_object* v_B_576_, lean_object* v_q_577_){
_start:
{
uint8_t v___x_578_; 
lean_inc_ref(v_q_577_);
lean_inc(v_B_576_);
lean_inc(v_A_575_);
v___x_578_ = lp_model_Strip_instDecidableHingeFin___redArg(v_inst_574_, v_A_575_, v_B_576_, v_q_577_);
if (v___x_578_ == 0)
{
lean_dec_ref(v_q_577_);
lean_dec(v_B_576_);
lean_dec(v_A_575_);
lean_dec_ref(v_S_573_);
return v___x_578_;
}
else
{
lean_object* v_iso_579_; lean_object* v___x_580_; lean_object* v_oppP_581_; lean_object* v___x_582_; lean_object* v___x_583_; lean_object* v___x_584_; lean_object* v___x_585_; lean_object* v___x_586_; uint8_t v___x_587_; 
v_iso_579_ = lean_ctor_get(v_S_573_, 0);
lean_inc_n(v_iso_579_, 2);
lean_dec_ref(v_S_573_);
v___x_580_ = ((lean_object*)(lp_model_Strip_frame));
v_oppP_581_ = lean_ctor_get(v___x_580_, 0);
v___x_582_ = ((lean_object*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0));
v___x_583_ = lean_alloc_closure((void*)(l_instDecidableEqBool___boxed), 2, 0);
lean_inc(v_oppP_581_);
lean_inc_ref(v_q_577_);
v___x_584_ = lean_apply_1(v_oppP_581_, v_q_577_);
v___x_585_ = lean_apply_2(v_iso_579_, v_B_576_, v___x_584_);
v___x_586_ = lean_apply_2(v_iso_579_, v_A_575_, v_q_577_);
v___x_587_ = l_instDecidableEqProd___redArg(v___x_582_, v___x_583_, v___x_585_, v___x_586_);
return v___x_587_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFoldedHingeFin___redArg___boxed(lean_object* v_S_588_, lean_object* v_inst_589_, lean_object* v_A_590_, lean_object* v_B_591_, lean_object* v_q_592_){
_start:
{
uint8_t v_res_593_; lean_object* v_r_594_; 
v_res_593_ = lp_model_Strip_instDecidableFoldedHingeFin___redArg(v_S_588_, v_inst_589_, v_A_590_, v_B_591_, v_q_592_);
v_r_594_ = lean_box(v_res_593_);
return v_r_594_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableFoldedHingeFin(lean_object* v_n_595_, lean_object* v_S_596_, lean_object* v_inst_597_, lean_object* v_A_598_, lean_object* v_B_599_, lean_object* v_q_600_){
_start:
{
uint8_t v___x_601_; 
v___x_601_ = lp_model_Strip_instDecidableFoldedHingeFin___redArg(v_S_596_, v_inst_597_, v_A_598_, v_B_599_, v_q_600_);
return v___x_601_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableFoldedHingeFin___boxed(lean_object* v_n_602_, lean_object* v_S_603_, lean_object* v_inst_604_, lean_object* v_A_605_, lean_object* v_B_606_, lean_object* v_q_607_){
_start:
{
uint8_t v_res_608_; lean_object* v_r_609_; 
v_res_608_ = lp_model_Strip_instDecidableFoldedHingeFin(v_n_602_, v_S_603_, v_inst_604_, v_A_605_, v_B_606_, v_q_607_);
lean_dec(v_n_602_);
v_r_609_ = lean_box(v_res_608_);
return v_r_609_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableNonInterleaving(uint8_t v_a_610_, uint8_t v_b_611_, uint8_t v_c_612_, uint8_t v_d_613_){
_start:
{
if (v_a_610_ == 0)
{
goto v___jp_622_;
}
else
{
if (v_b_611_ == 0)
{
goto v___jp_622_;
}
else
{
if (v_c_612_ == 0)
{
goto v___jp_622_;
}
else
{
if (v_d_613_ == 0)
{
goto v___jp_622_;
}
else
{
return v_d_613_;
}
}
}
}
v___jp_614_:
{
if (v_a_610_ == 0)
{
return v_a_610_;
}
else
{
if (v_c_612_ == 0)
{
return v_c_612_;
}
else
{
if (v_b_611_ == 0)
{
if (v_d_613_ == 0)
{
return v_c_612_;
}
else
{
return v_b_611_;
}
}
else
{
uint8_t v___x_615_; 
v___x_615_ = 0;
return v___x_615_;
}
}
}
}
v___jp_616_:
{
if (v_a_610_ == 0)
{
if (v_c_612_ == 0)
{
if (v_b_611_ == 0)
{
goto v___jp_614_;
}
else
{
if (v_d_613_ == 0)
{
goto v___jp_614_;
}
else
{
return v_d_613_;
}
}
}
else
{
goto v___jp_614_;
}
}
else
{
goto v___jp_614_;
}
}
v___jp_617_:
{
if (v_a_610_ == 0)
{
goto v___jp_616_;
}
else
{
if (v_c_612_ == 0)
{
goto v___jp_616_;
}
else
{
if (v_b_611_ == 0)
{
goto v___jp_616_;
}
else
{
if (v_d_613_ == 0)
{
goto v___jp_616_;
}
else
{
return v_d_613_;
}
}
}
}
}
v___jp_618_:
{
if (v_a_610_ == 0)
{
if (v_c_612_ == 0)
{
if (v_b_611_ == 0)
{
if (v_d_613_ == 0)
{
uint8_t v___x_619_; 
v___x_619_ = 1;
return v___x_619_;
}
else
{
goto v___jp_617_;
}
}
else
{
goto v___jp_617_;
}
}
else
{
goto v___jp_617_;
}
}
else
{
goto v___jp_617_;
}
}
v___jp_620_:
{
if (v_a_610_ == 0)
{
if (v_b_611_ == 0)
{
if (v_c_612_ == 0)
{
goto v___jp_618_;
}
else
{
if (v_d_613_ == 0)
{
goto v___jp_618_;
}
else
{
return v_d_613_;
}
}
}
else
{
goto v___jp_618_;
}
}
else
{
goto v___jp_618_;
}
}
v___jp_621_:
{
if (v_a_610_ == 0)
{
goto v___jp_620_;
}
else
{
if (v_b_611_ == 0)
{
goto v___jp_620_;
}
else
{
if (v_c_612_ == 0)
{
if (v_d_613_ == 0)
{
return v_b_611_;
}
else
{
goto v___jp_620_;
}
}
else
{
goto v___jp_620_;
}
}
}
}
v___jp_622_:
{
if (v_a_610_ == 0)
{
if (v_b_611_ == 0)
{
if (v_c_612_ == 0)
{
if (v_d_613_ == 0)
{
uint8_t v___x_623_; 
v___x_623_ = 1;
return v___x_623_;
}
else
{
goto v___jp_621_;
}
}
else
{
goto v___jp_621_;
}
}
else
{
goto v___jp_621_;
}
}
else
{
goto v___jp_621_;
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableNonInterleaving___boxed(lean_object* v_a_624_, lean_object* v_b_625_, lean_object* v_c_626_, lean_object* v_d_627_){
_start:
{
uint8_t v_a_boxed_628_; uint8_t v_b_boxed_629_; uint8_t v_c_boxed_630_; uint8_t v_d_boxed_631_; uint8_t v_res_632_; lean_object* v_r_633_; 
v_a_boxed_628_ = lean_unbox(v_a_624_);
v_b_boxed_629_ = lean_unbox(v_b_625_);
v_c_boxed_630_ = lean_unbox(v_c_626_);
v_d_boxed_631_ = lean_unbox(v_d_627_);
v_res_632_ = lp_model_Strip_instDecidableNonInterleaving(v_a_boxed_628_, v_b_boxed_629_, v_c_boxed_630_, v_d_boxed_631_);
v_r_633_ = lean_box(v_res_632_);
return v_r_633_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__0(lean_object* v_S_634_, lean_object* v_a_635_, lean_object* v_a_636_){
_start:
{
lean_object* v_lam_637_; lean_object* v___x_638_; uint8_t v___x_639_; 
v_lam_637_ = lean_ctor_get(v_S_634_, 1);
lean_inc_ref(v_lam_637_);
lean_dec_ref(v_S_634_);
v___x_638_ = lean_apply_2(v_lam_637_, v_a_635_, v_a_636_);
v___x_639_ = lean_unbox(v___x_638_);
return v___x_639_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__0___boxed(lean_object* v_S_640_, lean_object* v_a_641_, lean_object* v_a_642_){
_start:
{
uint8_t v_res_643_; lean_object* v_r_644_; 
v_res_643_ = lp_model_Strip_instDecidableOrderFin___lam__0(v_S_640_, v_a_641_, v_a_642_);
v_r_644_ = lean_box(v_res_643_);
return v_r_644_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__1(lean_object* v_a_645_, lean_object* v_a_646_){
_start:
{
uint8_t v___x_647_; 
v___x_647_ = lean_nat_dec_eq(v_a_645_, v_a_646_);
if (v___x_647_ == 0)
{
uint8_t v___x_648_; 
v___x_648_ = 1;
return v___x_648_;
}
else
{
uint8_t v___x_649_; 
v___x_649_ = 0;
return v___x_649_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__1___boxed(lean_object* v_a_650_, lean_object* v_a_651_){
_start:
{
uint8_t v_res_652_; lean_object* v_r_653_; 
v_res_652_ = lp_model_Strip_instDecidableOrderFin___lam__1(v_a_650_, v_a_651_);
lean_dec(v_a_651_);
lean_dec(v_a_650_);
v_r_653_ = lean_box(v_res_652_);
return v_r_653_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__2(lean_object* v___f_654_, lean_object* v_a_655_, lean_object* v_a_656_, lean_object* v_a_657_, lean_object* v_S_658_, lean_object* v_inst_659_, lean_object* v___f_660_, lean_object* v_a_661_){
_start:
{
lean_object* v___x_662_; uint8_t v___x_663_; 
lean_inc_ref(v___f_654_);
lean_inc(v_a_656_);
lean_inc(v_a_655_);
v___x_662_ = lean_apply_2(v___f_654_, v_a_655_, v_a_656_);
v___x_663_ = lean_unbox(v___x_662_);
if (v___x_663_ == 0)
{
uint8_t v___x_664_; 
lean_dec_ref(v_a_661_);
lean_dec_ref(v___f_660_);
lean_dec_ref(v_inst_659_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
lean_dec_ref(v___f_654_);
v___x_664_ = 1;
return v___x_664_;
}
else
{
lean_object* v___x_665_; uint8_t v___x_666_; 
lean_inc_ref(v___f_654_);
lean_inc(v_a_657_);
lean_inc(v_a_656_);
v___x_665_ = lean_apply_2(v___f_654_, v_a_656_, v_a_657_);
v___x_666_ = lean_unbox(v___x_665_);
if (v___x_666_ == 0)
{
uint8_t v___x_667_; 
lean_dec_ref(v_a_661_);
lean_dec_ref(v___f_660_);
lean_dec_ref(v_inst_659_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
lean_dec_ref(v___f_654_);
v___x_667_ = lean_unbox(v___x_662_);
return v___x_667_;
}
else
{
lean_object* v___x_668_; uint8_t v___x_669_; 
lean_inc(v_a_657_);
lean_inc(v_a_655_);
v___x_668_ = lean_apply_2(v___f_654_, v_a_655_, v_a_657_);
v___x_669_ = lean_unbox(v___x_668_);
if (v___x_669_ == 0)
{
uint8_t v___x_670_; 
lean_dec_ref(v_a_661_);
lean_dec_ref(v___f_660_);
lean_dec_ref(v_inst_659_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
v___x_670_ = lean_unbox(v___x_665_);
return v___x_670_;
}
else
{
uint8_t v___x_671_; 
lean_inc_ref(v_a_661_);
lean_inc(v_a_655_);
lean_inc_ref(v_inst_659_);
lean_inc_ref(v_S_658_);
v___x_671_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_658_, v_inst_659_, v_a_655_, v_a_661_);
if (v___x_671_ == 0)
{
uint8_t v___x_672_; 
lean_dec_ref(v_a_661_);
lean_dec_ref(v___f_660_);
lean_dec_ref(v_inst_659_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
v___x_672_ = lean_unbox(v___x_668_);
return v___x_672_;
}
else
{
uint8_t v___x_673_; 
lean_inc_ref(v_a_661_);
lean_inc(v_a_656_);
lean_inc_ref(v_inst_659_);
lean_inc_ref(v_S_658_);
v___x_673_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_658_, v_inst_659_, v_a_656_, v_a_661_);
if (v___x_673_ == 0)
{
lean_dec_ref(v_a_661_);
lean_dec_ref(v___f_660_);
lean_dec_ref(v_inst_659_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
return v___x_671_;
}
else
{
uint8_t v___x_674_; 
lean_inc(v_a_657_);
lean_inc_ref(v_S_658_);
v___x_674_ = lp_model_Strip_instDecidableFillsFin___redArg(v_S_658_, v_inst_659_, v_a_657_, v_a_661_);
if (v___x_674_ == 0)
{
lean_dec_ref(v___f_660_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
return v___x_673_;
}
else
{
lean_object* v___x_675_; uint8_t v___x_676_; 
lean_inc_ref(v___f_660_);
lean_inc(v_a_656_);
lean_inc(v_a_655_);
v___x_675_ = lean_apply_2(v___f_660_, v_a_655_, v_a_656_);
v___x_676_ = lean_unbox(v___x_675_);
if (v___x_676_ == 0)
{
lean_dec_ref(v___f_660_);
lean_dec_ref(v_S_658_);
lean_dec(v_a_657_);
lean_dec(v_a_656_);
lean_dec(v_a_655_);
return v___x_674_;
}
else
{
lean_object* v_lam_677_; lean_object* v___x_678_; uint8_t v___x_679_; 
v_lam_677_ = lean_ctor_get(v_S_658_, 1);
lean_inc_ref(v_lam_677_);
lean_dec_ref(v_S_658_);
lean_inc(v_a_657_);
v___x_678_ = lean_apply_2(v_lam_677_, v_a_656_, v_a_657_);
v___x_679_ = lean_unbox(v___x_678_);
if (v___x_679_ == 0)
{
uint8_t v___x_680_; 
lean_dec_ref(v___f_660_);
lean_dec(v_a_657_);
lean_dec(v_a_655_);
v___x_680_ = lean_unbox(v___x_675_);
return v___x_680_;
}
else
{
lean_object* v___x_681_; uint8_t v___x_682_; 
v___x_681_ = lean_apply_2(v___f_660_, v_a_655_, v_a_657_);
v___x_682_ = lean_unbox(v___x_681_);
return v___x_682_;
}
}
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__2___boxed(lean_object* v___f_683_, lean_object* v_a_684_, lean_object* v_a_685_, lean_object* v_a_686_, lean_object* v_S_687_, lean_object* v_inst_688_, lean_object* v___f_689_, lean_object* v_a_690_){
_start:
{
uint8_t v_res_691_; lean_object* v_r_692_; 
v_res_691_ = lp_model_Strip_instDecidableOrderFin___lam__2(v___f_683_, v_a_684_, v_a_685_, v_a_686_, v_S_687_, v_inst_688_, v___f_689_, v_a_690_);
v_r_692_ = lean_box(v_res_691_);
return v_r_692_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__3(lean_object* v___f_693_, lean_object* v_a_694_, lean_object* v_a_695_, lean_object* v_S_696_, lean_object* v_inst_697_, lean_object* v___f_698_, lean_object* v_a_699_){
_start:
{
lean_object* v___f_700_; uint8_t v___x_701_; 
v___f_700_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableOrderFin___lam__2___boxed), 8, 7);
lean_closure_set(v___f_700_, 0, v___f_693_);
lean_closure_set(v___f_700_, 1, v_a_694_);
lean_closure_set(v___f_700_, 2, v_a_695_);
lean_closure_set(v___f_700_, 3, v_a_699_);
lean_closure_set(v___f_700_, 4, v_S_696_);
lean_closure_set(v___f_700_, 5, v_inst_697_);
lean_closure_set(v___f_700_, 6, v___f_698_);
v___x_701_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_700_);
return v___x_701_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__3___boxed(lean_object* v___f_702_, lean_object* v_a_703_, lean_object* v_a_704_, lean_object* v_S_705_, lean_object* v_inst_706_, lean_object* v___f_707_, lean_object* v_a_708_){
_start:
{
uint8_t v_res_709_; lean_object* v_r_710_; 
v_res_709_ = lp_model_Strip_instDecidableOrderFin___lam__3(v___f_702_, v_a_703_, v_a_704_, v_S_705_, v_inst_706_, v___f_707_, v_a_708_);
v_r_710_ = lean_box(v_res_709_);
return v_r_710_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__4(lean_object* v___f_711_, lean_object* v_a_712_, lean_object* v_S_713_, lean_object* v_inst_714_, lean_object* v___f_715_, lean_object* v_n_716_, lean_object* v_a_717_){
_start:
{
lean_object* v___f_718_; uint8_t v___x_719_; 
v___f_718_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableOrderFin___lam__3___boxed), 7, 6);
lean_closure_set(v___f_718_, 0, v___f_711_);
lean_closure_set(v___f_718_, 1, v_a_712_);
lean_closure_set(v___f_718_, 2, v_a_717_);
lean_closure_set(v___f_718_, 3, v_S_713_);
lean_closure_set(v___f_718_, 4, v_inst_714_);
lean_closure_set(v___f_718_, 5, v___f_715_);
v___x_719_ = l_Nat_decidableForallFin___redArg(v_n_716_, v___f_718_);
return v___x_719_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__4___boxed(lean_object* v___f_720_, lean_object* v_a_721_, lean_object* v_S_722_, lean_object* v_inst_723_, lean_object* v___f_724_, lean_object* v_n_725_, lean_object* v_a_726_){
_start:
{
uint8_t v_res_727_; lean_object* v_r_728_; 
v_res_727_ = lp_model_Strip_instDecidableOrderFin___lam__4(v___f_720_, v_a_721_, v_S_722_, v_inst_723_, v___f_724_, v_n_725_, v_a_726_);
lean_dec(v_n_725_);
v_r_728_ = lean_box(v_res_727_);
return v_r_728_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin___lam__5(lean_object* v___f_729_, lean_object* v_S_730_, lean_object* v_inst_731_, lean_object* v___f_732_, lean_object* v_n_733_, lean_object* v_a_734_){
_start:
{
lean_object* v___f_735_; uint8_t v___x_736_; 
lean_inc(v_n_733_);
v___f_735_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableOrderFin___lam__4___boxed), 7, 6);
lean_closure_set(v___f_735_, 0, v___f_729_);
lean_closure_set(v___f_735_, 1, v_a_734_);
lean_closure_set(v___f_735_, 2, v_S_730_);
lean_closure_set(v___f_735_, 3, v_inst_731_);
lean_closure_set(v___f_735_, 4, v___f_732_);
lean_closure_set(v___f_735_, 5, v_n_733_);
v___x_736_ = l_Nat_decidableForallFin___redArg(v_n_733_, v___f_735_);
lean_dec(v_n_733_);
return v___x_736_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___lam__5___boxed(lean_object* v___f_737_, lean_object* v_S_738_, lean_object* v_inst_739_, lean_object* v___f_740_, lean_object* v_n_741_, lean_object* v_a_742_){
_start:
{
uint8_t v_res_743_; lean_object* v_r_744_; 
v_res_743_ = lp_model_Strip_instDecidableOrderFin___lam__5(v___f_737_, v_S_738_, v_inst_739_, v___f_740_, v_n_741_, v_a_742_);
v_r_744_ = lean_box(v_res_743_);
return v_r_744_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableOrderFin(lean_object* v_n_746_, lean_object* v_S_747_, lean_object* v_inst_748_){
_start:
{
lean_object* v___f_749_; lean_object* v___f_750_; lean_object* v___f_751_; uint8_t v___x_752_; 
lean_inc_ref(v_S_747_);
v___f_749_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableOrderFin___lam__0___boxed), 3, 1);
lean_closure_set(v___f_749_, 0, v_S_747_);
v___f_750_ = ((lean_object*)(lp_model_Strip_instDecidableOrderFin___closed__0));
lean_inc(v_n_746_);
v___f_751_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableOrderFin___lam__5___boxed), 6, 5);
lean_closure_set(v___f_751_, 0, v___f_750_);
lean_closure_set(v___f_751_, 1, v_S_747_);
lean_closure_set(v___f_751_, 2, v_inst_748_);
lean_closure_set(v___f_751_, 3, v___f_749_);
lean_closure_set(v___f_751_, 4, v_n_746_);
v___x_752_ = l_Nat_decidableForallFin___redArg(v_n_746_, v___f_751_);
lean_dec(v_n_746_);
return v___x_752_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableOrderFin___boxed(lean_object* v_n_753_, lean_object* v_S_754_, lean_object* v_inst_755_){
_start:
{
uint8_t v_res_756_; lean_object* v_r_757_; 
v_res_756_ = lp_model_Strip_instDecidableOrderFin(v_n_753_, v_S_754_, v_inst_755_);
v_r_757_ = lean_box(v_res_756_);
return v_r_757_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__0(lean_object* v_S_758_, lean_object* v_a_759_, lean_object* v_a_760_, lean_object* v_inst_761_, uint8_t v___x_762_, lean_object* v_a_763_, lean_object* v_a_764_){
_start:
{
lean_object* v_iso_765_; lean_object* v_lam_766_; lean_object* v___x_767_; uint8_t v___x_768_; 
v_iso_765_ = lean_ctor_get(v_S_758_, 0);
v_lam_766_ = lean_ctor_get(v_S_758_, 1);
lean_inc_ref(v_lam_766_);
lean_inc(v_iso_765_);
lean_inc(v_a_759_);
v___x_767_ = lean_apply_2(v_iso_765_, v_a_759_, v_a_760_);
lean_inc(v_a_764_);
v___x_768_ = lp_model_Strip_instDecidableFillsNbhdFin___redArg(v_S_758_, v_inst_761_, v_a_764_, v___x_767_);
if (v___x_768_ == 0)
{
lean_dec_ref(v_lam_766_);
lean_dec(v_a_764_);
lean_dec(v_a_763_);
lean_dec(v_a_759_);
return v___x_762_;
}
else
{
lean_object* v___x_769_; lean_object* v___x_770_; uint8_t v___x_771_; 
lean_inc_ref(v_lam_766_);
lean_inc(v_a_764_);
v___x_769_ = lean_apply_2(v_lam_766_, v_a_759_, v_a_764_);
v___x_770_ = lean_apply_2(v_lam_766_, v_a_763_, v_a_764_);
v___x_771_ = lean_unbox(v___x_769_);
if (v___x_771_ == 0)
{
uint8_t v___x_772_; 
v___x_772_ = lean_unbox(v___x_770_);
if (v___x_772_ == 0)
{
return v___x_768_;
}
else
{
uint8_t v___x_773_; 
v___x_773_ = lean_unbox(v___x_769_);
return v___x_773_;
}
}
else
{
uint8_t v___x_774_; 
v___x_774_ = lean_unbox(v___x_770_);
return v___x_774_;
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__0___boxed(lean_object* v_S_775_, lean_object* v_a_776_, lean_object* v_a_777_, lean_object* v_inst_778_, lean_object* v___x_779_, lean_object* v_a_780_, lean_object* v_a_781_){
_start:
{
uint8_t v___x_84__boxed_782_; uint8_t v_res_783_; lean_object* v_r_784_; 
v___x_84__boxed_782_ = lean_unbox(v___x_779_);
v_res_783_ = lp_model_Strip_instDecidableTortillaThroughFin___lam__0(v_S_775_, v_a_776_, v_a_777_, v_inst_778_, v___x_84__boxed_782_, v_a_780_, v_a_781_);
v_r_784_ = lean_box(v_res_783_);
return v_r_784_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__1(lean_object* v_S_785_, lean_object* v_inst_786_, lean_object* v_a_787_, lean_object* v_a_788_, lean_object* v_n_789_, lean_object* v_a_790_){
_start:
{
uint8_t v___x_791_; 
lean_inc_ref(v_a_790_);
lean_inc(v_a_788_);
lean_inc(v_a_787_);
lean_inc_ref(v_inst_786_);
lean_inc_ref(v_S_785_);
v___x_791_ = lp_model_Strip_instDecidableFlatHingeFin___redArg(v_S_785_, v_inst_786_, v_a_787_, v_a_788_, v_a_790_);
if (v___x_791_ == 0)
{
uint8_t v___x_792_; 
lean_dec_ref(v_a_790_);
lean_dec(v_a_788_);
lean_dec(v_a_787_);
lean_dec_ref(v_inst_786_);
lean_dec_ref(v_S_785_);
v___x_792_ = 1;
return v___x_792_;
}
else
{
lean_object* v___x_793_; lean_object* v___f_794_; uint8_t v___x_795_; 
v___x_793_ = lean_box(v___x_791_);
v___f_794_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaThroughFin___lam__0___boxed), 7, 6);
lean_closure_set(v___f_794_, 0, v_S_785_);
lean_closure_set(v___f_794_, 1, v_a_787_);
lean_closure_set(v___f_794_, 2, v_a_790_);
lean_closure_set(v___f_794_, 3, v_inst_786_);
lean_closure_set(v___f_794_, 4, v___x_793_);
lean_closure_set(v___f_794_, 5, v_a_788_);
v___x_795_ = l_Nat_decidableForallFin___redArg(v_n_789_, v___f_794_);
return v___x_795_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__1___boxed(lean_object* v_S_796_, lean_object* v_inst_797_, lean_object* v_a_798_, lean_object* v_a_799_, lean_object* v_n_800_, lean_object* v_a_801_){
_start:
{
uint8_t v_res_802_; lean_object* v_r_803_; 
v_res_802_ = lp_model_Strip_instDecidableTortillaThroughFin___lam__1(v_S_796_, v_inst_797_, v_a_798_, v_a_799_, v_n_800_, v_a_801_);
lean_dec(v_n_800_);
v_r_803_ = lean_box(v_res_802_);
return v_r_803_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__2(lean_object* v_S_804_, lean_object* v_inst_805_, lean_object* v_a_806_, lean_object* v_n_807_, lean_object* v_a_808_){
_start:
{
lean_object* v___f_809_; uint8_t v___x_810_; 
v___f_809_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaThroughFin___lam__1___boxed), 6, 5);
lean_closure_set(v___f_809_, 0, v_S_804_);
lean_closure_set(v___f_809_, 1, v_inst_805_);
lean_closure_set(v___f_809_, 2, v_a_806_);
lean_closure_set(v___f_809_, 3, v_a_808_);
lean_closure_set(v___f_809_, 4, v_n_807_);
v___x_810_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_809_);
return v___x_810_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__2___boxed(lean_object* v_S_811_, lean_object* v_inst_812_, lean_object* v_a_813_, lean_object* v_n_814_, lean_object* v_a_815_){
_start:
{
uint8_t v_res_816_; lean_object* v_r_817_; 
v_res_816_ = lp_model_Strip_instDecidableTortillaThroughFin___lam__2(v_S_811_, v_inst_812_, v_a_813_, v_n_814_, v_a_815_);
v_r_817_ = lean_box(v_res_816_);
return v_r_817_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin___lam__3(lean_object* v_S_818_, lean_object* v_inst_819_, lean_object* v_n_820_, lean_object* v_a_821_){
_start:
{
lean_object* v___f_822_; uint8_t v___x_823_; 
lean_inc(v_n_820_);
v___f_822_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaThroughFin___lam__2___boxed), 5, 4);
lean_closure_set(v___f_822_, 0, v_S_818_);
lean_closure_set(v___f_822_, 1, v_inst_819_);
lean_closure_set(v___f_822_, 2, v_a_821_);
lean_closure_set(v___f_822_, 3, v_n_820_);
v___x_823_ = l_Nat_decidableForallFin___redArg(v_n_820_, v___f_822_);
lean_dec(v_n_820_);
return v___x_823_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___lam__3___boxed(lean_object* v_S_824_, lean_object* v_inst_825_, lean_object* v_n_826_, lean_object* v_a_827_){
_start:
{
uint8_t v_res_828_; lean_object* v_r_829_; 
v_res_828_ = lp_model_Strip_instDecidableTortillaThroughFin___lam__3(v_S_824_, v_inst_825_, v_n_826_, v_a_827_);
v_r_829_ = lean_box(v_res_828_);
return v_r_829_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaThroughFin(lean_object* v_n_830_, lean_object* v_S_831_, lean_object* v_inst_832_){
_start:
{
lean_object* v___f_833_; uint8_t v___x_834_; 
lean_inc(v_n_830_);
v___f_833_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaThroughFin___lam__3___boxed), 4, 3);
lean_closure_set(v___f_833_, 0, v_S_831_);
lean_closure_set(v___f_833_, 1, v_inst_832_);
lean_closure_set(v___f_833_, 2, v_n_830_);
v___x_834_ = l_Nat_decidableForallFin___redArg(v_n_830_, v___f_833_);
lean_dec(v_n_830_);
return v___x_834_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaThroughFin___boxed(lean_object* v_n_835_, lean_object* v_S_836_, lean_object* v_inst_837_){
_start:
{
uint8_t v_res_838_; lean_object* v_r_839_; 
v_res_838_ = lp_model_Strip_instDecidableTortillaThroughFin(v_n_835_, v_S_836_, v_inst_837_);
v_r_839_ = lean_box(v_res_838_);
return v_r_839_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__0(lean_object* v_S_840_, lean_object* v_inst_841_, lean_object* v_a_842_, lean_object* v_a_843_, uint8_t v___x_844_, lean_object* v_a_845_, lean_object* v_a_846_, lean_object* v_a_847_, lean_object* v_a_848_){
_start:
{
uint8_t v___x_849_; 
lean_inc_ref(v_a_848_);
lean_inc(v_a_843_);
lean_inc(v_a_842_);
lean_inc_ref(v_S_840_);
v___x_849_ = lp_model_Strip_instDecidableFlatHingeFin___redArg(v_S_840_, v_inst_841_, v_a_842_, v_a_843_, v_a_848_);
if (v___x_849_ == 0)
{
lean_dec_ref(v_a_848_);
lean_dec(v_a_847_);
lean_dec_ref(v_a_846_);
lean_dec(v_a_845_);
lean_dec(v_a_843_);
lean_dec(v_a_842_);
lean_dec_ref(v_S_840_);
return v___x_844_;
}
else
{
lean_object* v_iso_850_; lean_object* v_lam_851_; lean_object* v___x_852_; lean_object* v___x_853_; lean_object* v___x_854_; lean_object* v___x_855_; uint8_t v___x_856_; 
v_iso_850_ = lean_ctor_get(v_S_840_, 0);
lean_inc_n(v_iso_850_, 2);
v_lam_851_ = lean_ctor_get(v_S_840_, 1);
lean_inc_ref(v_lam_851_);
lean_dec_ref(v_S_840_);
v___x_852_ = ((lean_object*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0));
v___x_853_ = lean_alloc_closure((void*)(l_instDecidableEqBool___boxed), 2, 0);
lean_inc(v_a_845_);
v___x_854_ = lean_apply_2(v_iso_850_, v_a_845_, v_a_846_);
lean_inc(v_a_842_);
v___x_855_ = lean_apply_2(v_iso_850_, v_a_842_, v_a_848_);
v___x_856_ = l_instDecidableEqProd___redArg(v___x_852_, v___x_853_, v___x_854_, v___x_855_);
if (v___x_856_ == 0)
{
lean_dec_ref(v_lam_851_);
lean_dec(v_a_847_);
lean_dec(v_a_845_);
lean_dec(v_a_843_);
lean_dec(v_a_842_);
return v___x_849_;
}
else
{
uint8_t v___x_857_; 
v___x_857_ = lean_nat_dec_eq(v_a_845_, v_a_842_);
if (v___x_857_ == 0)
{
lean_object* v___x_858_; lean_object* v___x_859_; uint8_t v___x_860_; 
lean_inc_ref(v_lam_851_);
v___x_858_ = lean_apply_2(v_lam_851_, v_a_845_, v_a_842_);
v___x_859_ = lean_apply_2(v_lam_851_, v_a_847_, v_a_843_);
v___x_860_ = lean_unbox(v___x_858_);
if (v___x_860_ == 0)
{
uint8_t v___x_861_; 
v___x_861_ = lean_unbox(v___x_859_);
if (v___x_861_ == 0)
{
return v___x_856_;
}
else
{
uint8_t v___x_862_; 
v___x_862_ = lean_unbox(v___x_858_);
return v___x_862_;
}
}
else
{
uint8_t v___x_863_; 
v___x_863_ = lean_unbox(v___x_859_);
return v___x_863_;
}
}
else
{
lean_dec_ref(v_lam_851_);
lean_dec(v_a_847_);
lean_dec(v_a_845_);
lean_dec(v_a_843_);
lean_dec(v_a_842_);
return v___x_856_;
}
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__0___boxed(lean_object* v_S_864_, lean_object* v_inst_865_, lean_object* v_a_866_, lean_object* v_a_867_, lean_object* v___x_868_, lean_object* v_a_869_, lean_object* v_a_870_, lean_object* v_a_871_, lean_object* v_a_872_){
_start:
{
uint8_t v___x_227__boxed_873_; uint8_t v_res_874_; lean_object* v_r_875_; 
v___x_227__boxed_873_ = lean_unbox(v___x_868_);
v_res_874_ = lp_model_Strip_instDecidableTortillaPairFin___lam__0(v_S_864_, v_inst_865_, v_a_866_, v_a_867_, v___x_227__boxed_873_, v_a_869_, v_a_870_, v_a_871_, v_a_872_);
v_r_875_ = lean_box(v_res_874_);
return v_r_875_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__1(lean_object* v_S_876_, lean_object* v_inst_877_, lean_object* v_a_878_, uint8_t v___x_879_, lean_object* v_a_880_, lean_object* v_a_881_, lean_object* v_a_882_, lean_object* v_a_883_){
_start:
{
lean_object* v___x_884_; lean_object* v___f_885_; uint8_t v___x_886_; 
v___x_884_ = lean_box(v___x_879_);
v___f_885_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaPairFin___lam__0___boxed), 9, 8);
lean_closure_set(v___f_885_, 0, v_S_876_);
lean_closure_set(v___f_885_, 1, v_inst_877_);
lean_closure_set(v___f_885_, 2, v_a_878_);
lean_closure_set(v___f_885_, 3, v_a_883_);
lean_closure_set(v___f_885_, 4, v___x_884_);
lean_closure_set(v___f_885_, 5, v_a_880_);
lean_closure_set(v___f_885_, 6, v_a_881_);
lean_closure_set(v___f_885_, 7, v_a_882_);
v___x_886_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_885_);
return v___x_886_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__1___boxed(lean_object* v_S_887_, lean_object* v_inst_888_, lean_object* v_a_889_, lean_object* v___x_890_, lean_object* v_a_891_, lean_object* v_a_892_, lean_object* v_a_893_, lean_object* v_a_894_){
_start:
{
uint8_t v___x_260__boxed_895_; uint8_t v_res_896_; lean_object* v_r_897_; 
v___x_260__boxed_895_ = lean_unbox(v___x_890_);
v_res_896_ = lp_model_Strip_instDecidableTortillaPairFin___lam__1(v_S_887_, v_inst_888_, v_a_889_, v___x_260__boxed_895_, v_a_891_, v_a_892_, v_a_893_, v_a_894_);
v_r_897_ = lean_box(v_res_896_);
return v_r_897_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__2(lean_object* v_S_898_, lean_object* v_inst_899_, uint8_t v___x_900_, lean_object* v_a_901_, lean_object* v_a_902_, lean_object* v_a_903_, lean_object* v_n_904_, lean_object* v_a_905_){
_start:
{
lean_object* v___x_906_; lean_object* v___f_907_; uint8_t v___x_908_; 
v___x_906_ = lean_box(v___x_900_);
v___f_907_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaPairFin___lam__1___boxed), 8, 7);
lean_closure_set(v___f_907_, 0, v_S_898_);
lean_closure_set(v___f_907_, 1, v_inst_899_);
lean_closure_set(v___f_907_, 2, v_a_905_);
lean_closure_set(v___f_907_, 3, v___x_906_);
lean_closure_set(v___f_907_, 4, v_a_901_);
lean_closure_set(v___f_907_, 5, v_a_902_);
lean_closure_set(v___f_907_, 6, v_a_903_);
v___x_908_ = l_Nat_decidableForallFin___redArg(v_n_904_, v___f_907_);
return v___x_908_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__2___boxed(lean_object* v_S_909_, lean_object* v_inst_910_, lean_object* v___x_911_, lean_object* v_a_912_, lean_object* v_a_913_, lean_object* v_a_914_, lean_object* v_n_915_, lean_object* v_a_916_){
_start:
{
uint8_t v___x_272__boxed_917_; uint8_t v_res_918_; lean_object* v_r_919_; 
v___x_272__boxed_917_ = lean_unbox(v___x_911_);
v_res_918_ = lp_model_Strip_instDecidableTortillaPairFin___lam__2(v_S_909_, v_inst_910_, v___x_272__boxed_917_, v_a_912_, v_a_913_, v_a_914_, v_n_915_, v_a_916_);
lean_dec(v_n_915_);
v_r_919_ = lean_box(v_res_918_);
return v_r_919_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__3(lean_object* v_S_920_, lean_object* v_inst_921_, lean_object* v_a_922_, lean_object* v_a_923_, lean_object* v_n_924_, lean_object* v_a_925_){
_start:
{
uint8_t v___x_926_; 
lean_inc_ref(v_a_925_);
lean_inc(v_a_923_);
lean_inc(v_a_922_);
lean_inc_ref(v_inst_921_);
lean_inc_ref(v_S_920_);
v___x_926_ = lp_model_Strip_instDecidableFlatHingeFin___redArg(v_S_920_, v_inst_921_, v_a_922_, v_a_923_, v_a_925_);
if (v___x_926_ == 0)
{
uint8_t v___x_927_; 
lean_dec_ref(v_a_925_);
lean_dec(v_n_924_);
lean_dec(v_a_923_);
lean_dec(v_a_922_);
lean_dec_ref(v_inst_921_);
lean_dec_ref(v_S_920_);
v___x_927_ = 1;
return v___x_927_;
}
else
{
lean_object* v___x_928_; lean_object* v___f_929_; uint8_t v___x_930_; 
v___x_928_ = lean_box(v___x_926_);
lean_inc(v_n_924_);
v___f_929_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaPairFin___lam__2___boxed), 8, 7);
lean_closure_set(v___f_929_, 0, v_S_920_);
lean_closure_set(v___f_929_, 1, v_inst_921_);
lean_closure_set(v___f_929_, 2, v___x_928_);
lean_closure_set(v___f_929_, 3, v_a_922_);
lean_closure_set(v___f_929_, 4, v_a_925_);
lean_closure_set(v___f_929_, 5, v_a_923_);
lean_closure_set(v___f_929_, 6, v_n_924_);
v___x_930_ = l_Nat_decidableForallFin___redArg(v_n_924_, v___f_929_);
lean_dec(v_n_924_);
return v___x_930_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__3___boxed(lean_object* v_S_931_, lean_object* v_inst_932_, lean_object* v_a_933_, lean_object* v_a_934_, lean_object* v_n_935_, lean_object* v_a_936_){
_start:
{
uint8_t v_res_937_; lean_object* v_r_938_; 
v_res_937_ = lp_model_Strip_instDecidableTortillaPairFin___lam__3(v_S_931_, v_inst_932_, v_a_933_, v_a_934_, v_n_935_, v_a_936_);
v_r_938_ = lean_box(v_res_937_);
return v_r_938_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__4(lean_object* v_S_939_, lean_object* v_inst_940_, lean_object* v_a_941_, lean_object* v_n_942_, lean_object* v_a_943_){
_start:
{
lean_object* v___f_944_; uint8_t v___x_945_; 
v___f_944_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaPairFin___lam__3___boxed), 6, 5);
lean_closure_set(v___f_944_, 0, v_S_939_);
lean_closure_set(v___f_944_, 1, v_inst_940_);
lean_closure_set(v___f_944_, 2, v_a_941_);
lean_closure_set(v___f_944_, 3, v_a_943_);
lean_closure_set(v___f_944_, 4, v_n_942_);
v___x_945_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_944_);
return v___x_945_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__4___boxed(lean_object* v_S_946_, lean_object* v_inst_947_, lean_object* v_a_948_, lean_object* v_n_949_, lean_object* v_a_950_){
_start:
{
uint8_t v_res_951_; lean_object* v_r_952_; 
v_res_951_ = lp_model_Strip_instDecidableTortillaPairFin___lam__4(v_S_946_, v_inst_947_, v_a_948_, v_n_949_, v_a_950_);
v_r_952_ = lean_box(v_res_951_);
return v_r_952_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin___lam__5(lean_object* v_S_953_, lean_object* v_inst_954_, lean_object* v_n_955_, lean_object* v_a_956_){
_start:
{
lean_object* v___f_957_; uint8_t v___x_958_; 
lean_inc(v_n_955_);
v___f_957_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaPairFin___lam__4___boxed), 5, 4);
lean_closure_set(v___f_957_, 0, v_S_953_);
lean_closure_set(v___f_957_, 1, v_inst_954_);
lean_closure_set(v___f_957_, 2, v_a_956_);
lean_closure_set(v___f_957_, 3, v_n_955_);
v___x_958_ = l_Nat_decidableForallFin___redArg(v_n_955_, v___f_957_);
lean_dec(v_n_955_);
return v___x_958_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___lam__5___boxed(lean_object* v_S_959_, lean_object* v_inst_960_, lean_object* v_n_961_, lean_object* v_a_962_){
_start:
{
uint8_t v_res_963_; lean_object* v_r_964_; 
v_res_963_ = lp_model_Strip_instDecidableTortillaPairFin___lam__5(v_S_959_, v_inst_960_, v_n_961_, v_a_962_);
v_r_964_ = lean_box(v_res_963_);
return v_r_964_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTortillaPairFin(lean_object* v_n_965_, lean_object* v_S_966_, lean_object* v_inst_967_){
_start:
{
lean_object* v___f_968_; uint8_t v___x_969_; 
lean_inc(v_n_965_);
v___f_968_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaPairFin___lam__5___boxed), 4, 3);
lean_closure_set(v___f_968_, 0, v_S_966_);
lean_closure_set(v___f_968_, 1, v_inst_967_);
lean_closure_set(v___f_968_, 2, v_n_965_);
v___x_969_ = l_Nat_decidableForallFin___redArg(v_n_965_, v___f_968_);
lean_dec(v_n_965_);
return v___x_969_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTortillaPairFin___boxed(lean_object* v_n_970_, lean_object* v_S_971_, lean_object* v_inst_972_){
_start:
{
uint8_t v_res_973_; lean_object* v_r_974_; 
v_res_973_ = lp_model_Strip_instDecidableTortillaPairFin(v_n_970_, v_S_971_, v_inst_972_);
v_r_974_ = lean_box(v_res_973_);
return v_r_974_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin___lam__1(lean_object* v_S_975_, lean_object* v_inst_976_, lean_object* v_a_977_, lean_object* v_a_978_, lean_object* v_n_979_, lean_object* v_a_980_){
_start:
{
uint8_t v___x_981_; 
lean_inc_ref(v_a_980_);
lean_inc(v_a_978_);
lean_inc(v_a_977_);
lean_inc_ref(v_inst_976_);
lean_inc_ref(v_S_975_);
v___x_981_ = lp_model_Strip_instDecidableFoldedHingeFin___redArg(v_S_975_, v_inst_976_, v_a_977_, v_a_978_, v_a_980_);
if (v___x_981_ == 0)
{
uint8_t v___x_982_; 
lean_dec_ref(v_a_980_);
lean_dec(v_a_978_);
lean_dec(v_a_977_);
lean_dec_ref(v_inst_976_);
lean_dec_ref(v_S_975_);
v___x_982_ = 1;
return v___x_982_;
}
else
{
lean_object* v___x_983_; lean_object* v___f_984_; uint8_t v___x_985_; 
v___x_983_ = lean_box(v___x_981_);
v___f_984_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTortillaThroughFin___lam__0___boxed), 7, 6);
lean_closure_set(v___f_984_, 0, v_S_975_);
lean_closure_set(v___f_984_, 1, v_a_977_);
lean_closure_set(v___f_984_, 2, v_a_980_);
lean_closure_set(v___f_984_, 3, v_inst_976_);
lean_closure_set(v___f_984_, 4, v___x_983_);
lean_closure_set(v___f_984_, 5, v_a_978_);
v___x_985_ = l_Nat_decidableForallFin___redArg(v_n_979_, v___f_984_);
return v___x_985_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___lam__1___boxed(lean_object* v_S_986_, lean_object* v_inst_987_, lean_object* v_a_988_, lean_object* v_a_989_, lean_object* v_n_990_, lean_object* v_a_991_){
_start:
{
uint8_t v_res_992_; lean_object* v_r_993_; 
v_res_992_ = lp_model_Strip_instDecidableTacoTortillaFin___lam__1(v_S_986_, v_inst_987_, v_a_988_, v_a_989_, v_n_990_, v_a_991_);
lean_dec(v_n_990_);
v_r_993_ = lean_box(v_res_992_);
return v_r_993_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin___lam__0(lean_object* v_S_994_, lean_object* v_inst_995_, lean_object* v_a_996_, lean_object* v_n_997_, lean_object* v_a_998_){
_start:
{
lean_object* v___f_999_; uint8_t v___x_1000_; 
v___f_999_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTortillaFin___lam__1___boxed), 6, 5);
lean_closure_set(v___f_999_, 0, v_S_994_);
lean_closure_set(v___f_999_, 1, v_inst_995_);
lean_closure_set(v___f_999_, 2, v_a_996_);
lean_closure_set(v___f_999_, 3, v_a_998_);
lean_closure_set(v___f_999_, 4, v_n_997_);
v___x_1000_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_999_);
return v___x_1000_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___lam__0___boxed(lean_object* v_S_1001_, lean_object* v_inst_1002_, lean_object* v_a_1003_, lean_object* v_n_1004_, lean_object* v_a_1005_){
_start:
{
uint8_t v_res_1006_; lean_object* v_r_1007_; 
v_res_1006_ = lp_model_Strip_instDecidableTacoTortillaFin___lam__0(v_S_1001_, v_inst_1002_, v_a_1003_, v_n_1004_, v_a_1005_);
v_r_1007_ = lean_box(v_res_1006_);
return v_r_1007_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin___lam__2(lean_object* v_S_1008_, lean_object* v_inst_1009_, lean_object* v_n_1010_, lean_object* v_a_1011_){
_start:
{
lean_object* v___f_1012_; uint8_t v___x_1013_; 
lean_inc(v_n_1010_);
v___f_1012_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTortillaFin___lam__0___boxed), 5, 4);
lean_closure_set(v___f_1012_, 0, v_S_1008_);
lean_closure_set(v___f_1012_, 1, v_inst_1009_);
lean_closure_set(v___f_1012_, 2, v_a_1011_);
lean_closure_set(v___f_1012_, 3, v_n_1010_);
v___x_1013_ = l_Nat_decidableForallFin___redArg(v_n_1010_, v___f_1012_);
lean_dec(v_n_1010_);
return v___x_1013_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___lam__2___boxed(lean_object* v_S_1014_, lean_object* v_inst_1015_, lean_object* v_n_1016_, lean_object* v_a_1017_){
_start:
{
uint8_t v_res_1018_; lean_object* v_r_1019_; 
v_res_1018_ = lp_model_Strip_instDecidableTacoTortillaFin___lam__2(v_S_1014_, v_inst_1015_, v_n_1016_, v_a_1017_);
v_r_1019_ = lean_box(v_res_1018_);
return v_r_1019_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTortillaFin(lean_object* v_n_1020_, lean_object* v_S_1021_, lean_object* v_inst_1022_){
_start:
{
lean_object* v___f_1023_; uint8_t v___x_1024_; 
lean_inc(v_n_1020_);
v___f_1023_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTortillaFin___lam__2___boxed), 4, 3);
lean_closure_set(v___f_1023_, 0, v_S_1021_);
lean_closure_set(v___f_1023_, 1, v_inst_1022_);
lean_closure_set(v___f_1023_, 2, v_n_1020_);
v___x_1024_ = l_Nat_decidableForallFin___redArg(v_n_1020_, v___f_1023_);
lean_dec(v_n_1020_);
return v___x_1024_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTortillaFin___boxed(lean_object* v_n_1025_, lean_object* v_S_1026_, lean_object* v_inst_1027_){
_start:
{
uint8_t v_res_1028_; lean_object* v_r_1029_; 
v_res_1028_ = lp_model_Strip_instDecidableTacoTortillaFin(v_n_1025_, v_S_1026_, v_inst_1027_);
v_r_1029_ = lean_box(v_res_1028_);
return v_r_1029_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__1(lean_object* v_S_1030_, lean_object* v_inst_1031_, lean_object* v_a_1032_, lean_object* v_a_1033_, uint8_t v___x_1034_, lean_object* v_a_1035_, lean_object* v_a_1036_, lean_object* v___f_1037_, lean_object* v_a_1038_, lean_object* v_a_1039_){
_start:
{
uint8_t v___x_1040_; 
lean_inc_ref(v_a_1039_);
lean_inc(v_a_1033_);
lean_inc(v_a_1032_);
lean_inc_ref(v_S_1030_);
v___x_1040_ = lp_model_Strip_instDecidableFoldedHingeFin___redArg(v_S_1030_, v_inst_1031_, v_a_1032_, v_a_1033_, v_a_1039_);
if (v___x_1040_ == 0)
{
lean_dec_ref(v_a_1039_);
lean_dec(v_a_1038_);
lean_dec_ref(v___f_1037_);
lean_dec_ref(v_a_1036_);
lean_dec(v_a_1035_);
lean_dec(v_a_1033_);
lean_dec(v_a_1032_);
lean_dec_ref(v_S_1030_);
return v___x_1034_;
}
else
{
lean_object* v_iso_1041_; lean_object* v_lam_1042_; lean_object* v___x_1043_; lean_object* v___x_1044_; lean_object* v___x_1045_; lean_object* v___x_1046_; uint8_t v___x_1047_; 
v_iso_1041_ = lean_ctor_get(v_S_1030_, 0);
lean_inc_n(v_iso_1041_, 2);
v_lam_1042_ = lean_ctor_get(v_S_1030_, 1);
lean_inc_ref(v_lam_1042_);
lean_dec_ref(v_S_1030_);
v___x_1043_ = ((lean_object*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0));
v___x_1044_ = lean_alloc_closure((void*)(l_instDecidableEqBool___boxed), 2, 0);
lean_inc(v_a_1035_);
v___x_1045_ = lean_apply_2(v_iso_1041_, v_a_1035_, v_a_1036_);
lean_inc(v_a_1032_);
v___x_1046_ = lean_apply_2(v_iso_1041_, v_a_1032_, v_a_1039_);
v___x_1047_ = l_instDecidableEqProd___redArg(v___x_1043_, v___x_1044_, v___x_1045_, v___x_1046_);
if (v___x_1047_ == 0)
{
lean_dec_ref(v_lam_1042_);
lean_dec(v_a_1038_);
lean_dec_ref(v___f_1037_);
lean_dec(v_a_1035_);
lean_dec(v_a_1033_);
lean_dec(v_a_1032_);
return v___x_1040_;
}
else
{
lean_object* v___x_1048_; uint8_t v___x_1049_; 
lean_inc_ref(v___f_1037_);
lean_inc(v_a_1032_);
lean_inc(v_a_1035_);
v___x_1048_ = lean_apply_2(v___f_1037_, v_a_1035_, v_a_1032_);
v___x_1049_ = lean_unbox(v___x_1048_);
if (v___x_1049_ == 0)
{
lean_dec_ref(v_lam_1042_);
lean_dec(v_a_1038_);
lean_dec_ref(v___f_1037_);
lean_dec(v_a_1035_);
lean_dec(v_a_1033_);
lean_dec(v_a_1032_);
return v___x_1047_;
}
else
{
lean_object* v___x_1050_; uint8_t v___x_1051_; 
lean_inc_ref(v___f_1037_);
lean_inc(v_a_1033_);
lean_inc(v_a_1035_);
v___x_1050_ = lean_apply_2(v___f_1037_, v_a_1035_, v_a_1033_);
v___x_1051_ = lean_unbox(v___x_1050_);
if (v___x_1051_ == 0)
{
uint8_t v___x_1052_; 
lean_dec_ref(v_lam_1042_);
lean_dec(v_a_1038_);
lean_dec_ref(v___f_1037_);
lean_dec(v_a_1035_);
lean_dec(v_a_1033_);
lean_dec(v_a_1032_);
v___x_1052_ = lean_unbox(v___x_1048_);
return v___x_1052_;
}
else
{
lean_object* v___x_1053_; uint8_t v___x_1054_; 
lean_inc_ref(v___f_1037_);
lean_inc(v_a_1032_);
lean_inc(v_a_1038_);
v___x_1053_ = lean_apply_2(v___f_1037_, v_a_1038_, v_a_1032_);
v___x_1054_ = lean_unbox(v___x_1053_);
if (v___x_1054_ == 0)
{
uint8_t v___x_1055_; 
lean_dec_ref(v_lam_1042_);
lean_dec(v_a_1038_);
lean_dec_ref(v___f_1037_);
lean_dec(v_a_1035_);
lean_dec(v_a_1033_);
lean_dec(v_a_1032_);
v___x_1055_ = lean_unbox(v___x_1050_);
return v___x_1055_;
}
else
{
lean_object* v___x_1056_; uint8_t v___x_1057_; 
lean_inc(v_a_1033_);
lean_inc(v_a_1038_);
v___x_1056_ = lean_apply_2(v___f_1037_, v_a_1038_, v_a_1033_);
v___x_1057_ = lean_unbox(v___x_1056_);
if (v___x_1057_ == 0)
{
uint8_t v___x_1058_; 
lean_dec_ref(v_lam_1042_);
lean_dec(v_a_1038_);
lean_dec(v_a_1035_);
lean_dec(v_a_1033_);
lean_dec(v_a_1032_);
v___x_1058_ = lean_unbox(v___x_1053_);
return v___x_1058_;
}
else
{
lean_object* v___x_1059_; lean_object* v___x_1060_; lean_object* v___x_1061_; lean_object* v___x_1062_; uint8_t v___x_1063_; uint8_t v___x_1064_; uint8_t v___x_1065_; uint8_t v___x_1066_; uint8_t v___x_1067_; 
lean_inc_ref_n(v_lam_1042_, 3);
lean_inc(v_a_1032_);
lean_inc(v_a_1035_);
v___x_1059_ = lean_apply_2(v_lam_1042_, v_a_1035_, v_a_1032_);
lean_inc(v_a_1033_);
v___x_1060_ = lean_apply_2(v_lam_1042_, v_a_1035_, v_a_1033_);
lean_inc(v_a_1038_);
v___x_1061_ = lean_apply_2(v_lam_1042_, v_a_1038_, v_a_1032_);
v___x_1062_ = lean_apply_2(v_lam_1042_, v_a_1038_, v_a_1033_);
v___x_1063_ = lean_unbox(v___x_1059_);
v___x_1064_ = lean_unbox(v___x_1060_);
v___x_1065_ = lean_unbox(v___x_1061_);
v___x_1066_ = lean_unbox(v___x_1062_);
v___x_1067_ = lp_model_Strip_instDecidableNonInterleaving(v___x_1063_, v___x_1064_, v___x_1065_, v___x_1066_);
return v___x_1067_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__1___boxed(lean_object* v_S_1068_, lean_object* v_inst_1069_, lean_object* v_a_1070_, lean_object* v_a_1071_, lean_object* v___x_1072_, lean_object* v_a_1073_, lean_object* v_a_1074_, lean_object* v___f_1075_, lean_object* v_a_1076_, lean_object* v_a_1077_){
_start:
{
uint8_t v___x_262__boxed_1078_; uint8_t v_res_1079_; lean_object* v_r_1080_; 
v___x_262__boxed_1078_ = lean_unbox(v___x_1072_);
v_res_1079_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__1(v_S_1068_, v_inst_1069_, v_a_1070_, v_a_1071_, v___x_262__boxed_1078_, v_a_1073_, v_a_1074_, v___f_1075_, v_a_1076_, v_a_1077_);
v_r_1080_ = lean_box(v_res_1079_);
return v_r_1080_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__0(lean_object* v_S_1081_, lean_object* v_inst_1082_, lean_object* v_a_1083_, uint8_t v___x_1084_, lean_object* v_a_1085_, lean_object* v_a_1086_, lean_object* v___f_1087_, lean_object* v_a_1088_, lean_object* v_a_1089_){
_start:
{
lean_object* v___x_1090_; lean_object* v___f_1091_; uint8_t v___x_1092_; 
v___x_1090_ = lean_box(v___x_1084_);
v___f_1091_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__1___boxed), 10, 9);
lean_closure_set(v___f_1091_, 0, v_S_1081_);
lean_closure_set(v___f_1091_, 1, v_inst_1082_);
lean_closure_set(v___f_1091_, 2, v_a_1083_);
lean_closure_set(v___f_1091_, 3, v_a_1089_);
lean_closure_set(v___f_1091_, 4, v___x_1090_);
lean_closure_set(v___f_1091_, 5, v_a_1085_);
lean_closure_set(v___f_1091_, 6, v_a_1086_);
lean_closure_set(v___f_1091_, 7, v___f_1087_);
lean_closure_set(v___f_1091_, 8, v_a_1088_);
v___x_1092_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_1091_);
return v___x_1092_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__0___boxed(lean_object* v_S_1093_, lean_object* v_inst_1094_, lean_object* v_a_1095_, lean_object* v___x_1096_, lean_object* v_a_1097_, lean_object* v_a_1098_, lean_object* v___f_1099_, lean_object* v_a_1100_, lean_object* v_a_1101_){
_start:
{
uint8_t v___x_324__boxed_1102_; uint8_t v_res_1103_; lean_object* v_r_1104_; 
v___x_324__boxed_1102_ = lean_unbox(v___x_1096_);
v_res_1103_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__0(v_S_1093_, v_inst_1094_, v_a_1095_, v___x_324__boxed_1102_, v_a_1097_, v_a_1098_, v___f_1099_, v_a_1100_, v_a_1101_);
v_r_1104_ = lean_box(v_res_1103_);
return v_r_1104_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__2(lean_object* v_S_1105_, lean_object* v_inst_1106_, uint8_t v___x_1107_, lean_object* v_a_1108_, lean_object* v_a_1109_, lean_object* v___f_1110_, lean_object* v_a_1111_, lean_object* v_n_1112_, lean_object* v_a_1113_){
_start:
{
lean_object* v___x_1114_; lean_object* v___f_1115_; uint8_t v___x_1116_; 
v___x_1114_ = lean_box(v___x_1107_);
v___f_1115_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__0___boxed), 9, 8);
lean_closure_set(v___f_1115_, 0, v_S_1105_);
lean_closure_set(v___f_1115_, 1, v_inst_1106_);
lean_closure_set(v___f_1115_, 2, v_a_1113_);
lean_closure_set(v___f_1115_, 3, v___x_1114_);
lean_closure_set(v___f_1115_, 4, v_a_1108_);
lean_closure_set(v___f_1115_, 5, v_a_1109_);
lean_closure_set(v___f_1115_, 6, v___f_1110_);
lean_closure_set(v___f_1115_, 7, v_a_1111_);
v___x_1116_ = l_Nat_decidableForallFin___redArg(v_n_1112_, v___f_1115_);
return v___x_1116_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__2___boxed(lean_object* v_S_1117_, lean_object* v_inst_1118_, lean_object* v___x_1119_, lean_object* v_a_1120_, lean_object* v_a_1121_, lean_object* v___f_1122_, lean_object* v_a_1123_, lean_object* v_n_1124_, lean_object* v_a_1125_){
_start:
{
uint8_t v___x_339__boxed_1126_; uint8_t v_res_1127_; lean_object* v_r_1128_; 
v___x_339__boxed_1126_ = lean_unbox(v___x_1119_);
v_res_1127_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__2(v_S_1117_, v_inst_1118_, v___x_339__boxed_1126_, v_a_1120_, v_a_1121_, v___f_1122_, v_a_1123_, v_n_1124_, v_a_1125_);
lean_dec(v_n_1124_);
v_r_1128_ = lean_box(v_res_1127_);
return v_r_1128_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__3(lean_object* v_S_1129_, lean_object* v_inst_1130_, lean_object* v_a_1131_, lean_object* v_a_1132_, lean_object* v___f_1133_, lean_object* v_n_1134_, lean_object* v_a_1135_){
_start:
{
uint8_t v___x_1136_; 
lean_inc_ref(v_a_1135_);
lean_inc(v_a_1132_);
lean_inc(v_a_1131_);
lean_inc_ref(v_inst_1130_);
lean_inc_ref(v_S_1129_);
v___x_1136_ = lp_model_Strip_instDecidableFoldedHingeFin___redArg(v_S_1129_, v_inst_1130_, v_a_1131_, v_a_1132_, v_a_1135_);
if (v___x_1136_ == 0)
{
uint8_t v___x_1137_; 
lean_dec_ref(v_a_1135_);
lean_dec(v_n_1134_);
lean_dec_ref(v___f_1133_);
lean_dec(v_a_1132_);
lean_dec(v_a_1131_);
lean_dec_ref(v_inst_1130_);
lean_dec_ref(v_S_1129_);
v___x_1137_ = 1;
return v___x_1137_;
}
else
{
lean_object* v___x_1138_; lean_object* v___f_1139_; uint8_t v___x_1140_; 
v___x_1138_ = lean_box(v___x_1136_);
lean_inc(v_n_1134_);
v___f_1139_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__2___boxed), 9, 8);
lean_closure_set(v___f_1139_, 0, v_S_1129_);
lean_closure_set(v___f_1139_, 1, v_inst_1130_);
lean_closure_set(v___f_1139_, 2, v___x_1138_);
lean_closure_set(v___f_1139_, 3, v_a_1131_);
lean_closure_set(v___f_1139_, 4, v_a_1135_);
lean_closure_set(v___f_1139_, 5, v___f_1133_);
lean_closure_set(v___f_1139_, 6, v_a_1132_);
lean_closure_set(v___f_1139_, 7, v_n_1134_);
v___x_1140_ = l_Nat_decidableForallFin___redArg(v_n_1134_, v___f_1139_);
lean_dec(v_n_1134_);
return v___x_1140_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__3___boxed(lean_object* v_S_1141_, lean_object* v_inst_1142_, lean_object* v_a_1143_, lean_object* v_a_1144_, lean_object* v___f_1145_, lean_object* v_n_1146_, lean_object* v_a_1147_){
_start:
{
uint8_t v_res_1148_; lean_object* v_r_1149_; 
v_res_1148_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__3(v_S_1141_, v_inst_1142_, v_a_1143_, v_a_1144_, v___f_1145_, v_n_1146_, v_a_1147_);
v_r_1149_ = lean_box(v_res_1148_);
return v_r_1149_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__4(lean_object* v_S_1150_, lean_object* v_inst_1151_, lean_object* v_a_1152_, lean_object* v___f_1153_, lean_object* v_n_1154_, lean_object* v_a_1155_){
_start:
{
lean_object* v___f_1156_; uint8_t v___x_1157_; 
v___f_1156_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__3___boxed), 7, 6);
lean_closure_set(v___f_1156_, 0, v_S_1150_);
lean_closure_set(v___f_1156_, 1, v_inst_1151_);
lean_closure_set(v___f_1156_, 2, v_a_1152_);
lean_closure_set(v___f_1156_, 3, v_a_1155_);
lean_closure_set(v___f_1156_, 4, v___f_1153_);
lean_closure_set(v___f_1156_, 5, v_n_1154_);
v___x_1157_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_1156_);
return v___x_1157_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__4___boxed(lean_object* v_S_1158_, lean_object* v_inst_1159_, lean_object* v_a_1160_, lean_object* v___f_1161_, lean_object* v_n_1162_, lean_object* v_a_1163_){
_start:
{
uint8_t v_res_1164_; lean_object* v_r_1165_; 
v_res_1164_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__4(v_S_1158_, v_inst_1159_, v_a_1160_, v___f_1161_, v_n_1162_, v_a_1163_);
v_r_1165_ = lean_box(v_res_1164_);
return v_r_1165_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__5(lean_object* v_S_1166_, lean_object* v_inst_1167_, lean_object* v___f_1168_, lean_object* v_n_1169_, lean_object* v_a_1170_){
_start:
{
lean_object* v___f_1171_; uint8_t v___x_1172_; 
lean_inc(v_n_1169_);
v___f_1171_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__4___boxed), 6, 5);
lean_closure_set(v___f_1171_, 0, v_S_1166_);
lean_closure_set(v___f_1171_, 1, v_inst_1167_);
lean_closure_set(v___f_1171_, 2, v_a_1170_);
lean_closure_set(v___f_1171_, 3, v___f_1168_);
lean_closure_set(v___f_1171_, 4, v_n_1169_);
v___x_1172_ = l_Nat_decidableForallFin___redArg(v_n_1169_, v___f_1171_);
lean_dec(v_n_1169_);
return v___x_1172_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__5___boxed(lean_object* v_S_1173_, lean_object* v_inst_1174_, lean_object* v___f_1175_, lean_object* v_n_1176_, lean_object* v_a_1177_){
_start:
{
uint8_t v_res_1178_; lean_object* v_r_1179_; 
v_res_1178_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__5(v_S_1173_, v_inst_1174_, v___f_1175_, v_n_1176_, v_a_1177_);
v_r_1179_ = lean_box(v_res_1178_);
return v_r_1179_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving(lean_object* v_n_1180_, lean_object* v_S_1181_, lean_object* v_inst_1182_){
_start:
{
lean_object* v___f_1183_; lean_object* v___f_1184_; uint8_t v___x_1185_; 
v___f_1183_ = ((lean_object*)(lp_model_Strip_instDecidableOrderFin___closed__0));
lean_inc(v_n_1180_);
v___f_1184_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___lam__5___boxed), 5, 4);
lean_closure_set(v___f_1184_, 0, v_S_1181_);
lean_closure_set(v___f_1184_, 1, v_inst_1182_);
lean_closure_set(v___f_1184_, 2, v___f_1183_);
lean_closure_set(v___f_1184_, 3, v_n_1180_);
v___x_1185_ = l_Nat_decidableForallFin___redArg(v_n_1180_, v___f_1184_);
lean_dec(v_n_1180_);
return v___x_1185_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving___boxed(lean_object* v_n_1186_, lean_object* v_S_1187_, lean_object* v_inst_1188_){
_start:
{
uint8_t v_res_1189_; lean_object* v_r_1190_; 
v_res_1189_ = lp_model_Strip_instDecidableTacoTacoWithFinNonInterleaving(v_n_1186_, v_S_1187_, v_inst_1188_);
v_r_1190_ = lean_box(v_res_1189_);
return v_r_1190_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__0(lean_object* v_S_1191_, lean_object* v_inst_1192_, lean_object* v_a_1193_, lean_object* v_a_1194_, uint8_t v___x_1195_, lean_object* v_a_1196_, lean_object* v_a_1197_, lean_object* v_a_1198_, lean_object* v_a_1199_){
_start:
{
uint8_t v___x_1200_; 
lean_inc_ref(v_a_1199_);
lean_inc(v_a_1193_);
lean_inc_ref(v_S_1191_);
v___x_1200_ = lp_model_Strip_instDecidableFlatHingeFin___redArg(v_S_1191_, v_inst_1192_, v_a_1193_, v_a_1194_, v_a_1199_);
if (v___x_1200_ == 0)
{
lean_dec_ref(v_a_1199_);
lean_dec(v_a_1198_);
lean_dec_ref(v_a_1197_);
lean_dec(v_a_1196_);
lean_dec(v_a_1193_);
lean_dec_ref(v_S_1191_);
return v___x_1195_;
}
else
{
lean_object* v_iso_1201_; lean_object* v_lam_1202_; lean_object* v___x_1203_; lean_object* v___x_1204_; lean_object* v___x_1205_; lean_object* v___x_1206_; uint8_t v___x_1207_; 
v_iso_1201_ = lean_ctor_get(v_S_1191_, 0);
lean_inc_n(v_iso_1201_, 2);
v_lam_1202_ = lean_ctor_get(v_S_1191_, 1);
lean_inc_ref(v_lam_1202_);
lean_dec_ref(v_S_1191_);
v___x_1203_ = ((lean_object*)(lp_model_Strip_instDecidableFillsFin___redArg___lam__0___closed__0));
v___x_1204_ = lean_alloc_closure((void*)(l_instDecidableEqBool___boxed), 2, 0);
lean_inc(v_a_1196_);
v___x_1205_ = lean_apply_2(v_iso_1201_, v_a_1196_, v_a_1197_);
lean_inc(v_a_1193_);
v___x_1206_ = lean_apply_2(v_iso_1201_, v_a_1193_, v_a_1199_);
v___x_1207_ = l_instDecidableEqProd___redArg(v___x_1203_, v___x_1204_, v___x_1205_, v___x_1206_);
if (v___x_1207_ == 0)
{
lean_dec_ref(v_lam_1202_);
lean_dec(v_a_1198_);
lean_dec(v_a_1196_);
lean_dec(v_a_1193_);
return v___x_1200_;
}
else
{
uint8_t v___x_1208_; 
v___x_1208_ = lean_nat_dec_eq(v_a_1196_, v_a_1193_);
if (v___x_1208_ == 0)
{
uint8_t v___x_1209_; 
v___x_1209_ = lean_nat_dec_eq(v_a_1198_, v_a_1193_);
if (v___x_1209_ == 0)
{
lean_object* v___x_1210_; lean_object* v___x_1211_; uint8_t v___x_1212_; 
lean_inc_ref(v_lam_1202_);
lean_inc(v_a_1193_);
v___x_1210_ = lean_apply_2(v_lam_1202_, v_a_1196_, v_a_1193_);
v___x_1211_ = lean_apply_2(v_lam_1202_, v_a_1198_, v_a_1193_);
v___x_1212_ = lean_unbox(v___x_1210_);
if (v___x_1212_ == 0)
{
uint8_t v___x_1213_; 
v___x_1213_ = lean_unbox(v___x_1211_);
if (v___x_1213_ == 0)
{
return v___x_1207_;
}
else
{
uint8_t v___x_1214_; 
v___x_1214_ = lean_unbox(v___x_1210_);
return v___x_1214_;
}
}
else
{
uint8_t v___x_1215_; 
v___x_1215_ = lean_unbox(v___x_1211_);
return v___x_1215_;
}
}
else
{
lean_dec_ref(v_lam_1202_);
lean_dec(v_a_1198_);
lean_dec(v_a_1196_);
lean_dec(v_a_1193_);
return v___x_1207_;
}
}
else
{
lean_dec_ref(v_lam_1202_);
lean_dec(v_a_1198_);
lean_dec(v_a_1196_);
lean_dec(v_a_1193_);
return v___x_1207_;
}
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__0___boxed(lean_object* v_S_1216_, lean_object* v_inst_1217_, lean_object* v_a_1218_, lean_object* v_a_1219_, lean_object* v___x_1220_, lean_object* v_a_1221_, lean_object* v_a_1222_, lean_object* v_a_1223_, lean_object* v_a_1224_){
_start:
{
uint8_t v___x_238__boxed_1225_; uint8_t v_res_1226_; lean_object* v_r_1227_; 
v___x_238__boxed_1225_ = lean_unbox(v___x_1220_);
v_res_1226_ = lp_model_Strip_instDecidableTacoFlatFin___lam__0(v_S_1216_, v_inst_1217_, v_a_1218_, v_a_1219_, v___x_238__boxed_1225_, v_a_1221_, v_a_1222_, v_a_1223_, v_a_1224_);
v_r_1227_ = lean_box(v_res_1226_);
return v_r_1227_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__1(lean_object* v_S_1228_, lean_object* v_inst_1229_, lean_object* v_a_1230_, uint8_t v___x_1231_, lean_object* v_a_1232_, lean_object* v_a_1233_, lean_object* v_a_1234_, lean_object* v_a_1235_){
_start:
{
lean_object* v___x_1236_; lean_object* v___f_1237_; uint8_t v___x_1238_; 
v___x_1236_ = lean_box(v___x_1231_);
v___f_1237_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoFlatFin___lam__0___boxed), 9, 8);
lean_closure_set(v___f_1237_, 0, v_S_1228_);
lean_closure_set(v___f_1237_, 1, v_inst_1229_);
lean_closure_set(v___f_1237_, 2, v_a_1230_);
lean_closure_set(v___f_1237_, 3, v_a_1235_);
lean_closure_set(v___f_1237_, 4, v___x_1236_);
lean_closure_set(v___f_1237_, 5, v_a_1232_);
lean_closure_set(v___f_1237_, 6, v_a_1233_);
lean_closure_set(v___f_1237_, 7, v_a_1234_);
v___x_1238_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_1237_);
return v___x_1238_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__1___boxed(lean_object* v_S_1239_, lean_object* v_inst_1240_, lean_object* v_a_1241_, lean_object* v___x_1242_, lean_object* v_a_1243_, lean_object* v_a_1244_, lean_object* v_a_1245_, lean_object* v_a_1246_){
_start:
{
uint8_t v___x_273__boxed_1247_; uint8_t v_res_1248_; lean_object* v_r_1249_; 
v___x_273__boxed_1247_ = lean_unbox(v___x_1242_);
v_res_1248_ = lp_model_Strip_instDecidableTacoFlatFin___lam__1(v_S_1239_, v_inst_1240_, v_a_1241_, v___x_273__boxed_1247_, v_a_1243_, v_a_1244_, v_a_1245_, v_a_1246_);
v_r_1249_ = lean_box(v_res_1248_);
return v_r_1249_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__2(lean_object* v_S_1250_, lean_object* v_inst_1251_, uint8_t v___x_1252_, lean_object* v_a_1253_, lean_object* v_a_1254_, lean_object* v_a_1255_, lean_object* v_n_1256_, lean_object* v_a_1257_){
_start:
{
lean_object* v___x_1258_; lean_object* v___f_1259_; uint8_t v___x_1260_; 
v___x_1258_ = lean_box(v___x_1252_);
v___f_1259_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoFlatFin___lam__1___boxed), 8, 7);
lean_closure_set(v___f_1259_, 0, v_S_1250_);
lean_closure_set(v___f_1259_, 1, v_inst_1251_);
lean_closure_set(v___f_1259_, 2, v_a_1257_);
lean_closure_set(v___f_1259_, 3, v___x_1258_);
lean_closure_set(v___f_1259_, 4, v_a_1253_);
lean_closure_set(v___f_1259_, 5, v_a_1254_);
lean_closure_set(v___f_1259_, 6, v_a_1255_);
v___x_1260_ = l_Nat_decidableForallFin___redArg(v_n_1256_, v___f_1259_);
return v___x_1260_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__2___boxed(lean_object* v_S_1261_, lean_object* v_inst_1262_, lean_object* v___x_1263_, lean_object* v_a_1264_, lean_object* v_a_1265_, lean_object* v_a_1266_, lean_object* v_n_1267_, lean_object* v_a_1268_){
_start:
{
uint8_t v___x_285__boxed_1269_; uint8_t v_res_1270_; lean_object* v_r_1271_; 
v___x_285__boxed_1269_ = lean_unbox(v___x_1263_);
v_res_1270_ = lp_model_Strip_instDecidableTacoFlatFin___lam__2(v_S_1261_, v_inst_1262_, v___x_285__boxed_1269_, v_a_1264_, v_a_1265_, v_a_1266_, v_n_1267_, v_a_1268_);
lean_dec(v_n_1267_);
v_r_1271_ = lean_box(v_res_1270_);
return v_r_1271_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__3(lean_object* v_S_1272_, lean_object* v_inst_1273_, lean_object* v_a_1274_, lean_object* v_a_1275_, lean_object* v_n_1276_, lean_object* v_a_1277_){
_start:
{
uint8_t v___x_1278_; 
lean_inc_ref(v_a_1277_);
lean_inc(v_a_1275_);
lean_inc(v_a_1274_);
lean_inc_ref(v_inst_1273_);
lean_inc_ref(v_S_1272_);
v___x_1278_ = lp_model_Strip_instDecidableFoldedHingeFin___redArg(v_S_1272_, v_inst_1273_, v_a_1274_, v_a_1275_, v_a_1277_);
if (v___x_1278_ == 0)
{
uint8_t v___x_1279_; 
lean_dec_ref(v_a_1277_);
lean_dec(v_n_1276_);
lean_dec(v_a_1275_);
lean_dec(v_a_1274_);
lean_dec_ref(v_inst_1273_);
lean_dec_ref(v_S_1272_);
v___x_1279_ = 1;
return v___x_1279_;
}
else
{
lean_object* v___x_1280_; lean_object* v___f_1281_; uint8_t v___x_1282_; 
v___x_1280_ = lean_box(v___x_1278_);
lean_inc(v_n_1276_);
v___f_1281_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoFlatFin___lam__2___boxed), 8, 7);
lean_closure_set(v___f_1281_, 0, v_S_1272_);
lean_closure_set(v___f_1281_, 1, v_inst_1273_);
lean_closure_set(v___f_1281_, 2, v___x_1280_);
lean_closure_set(v___f_1281_, 3, v_a_1274_);
lean_closure_set(v___f_1281_, 4, v_a_1277_);
lean_closure_set(v___f_1281_, 5, v_a_1275_);
lean_closure_set(v___f_1281_, 6, v_n_1276_);
v___x_1282_ = l_Nat_decidableForallFin___redArg(v_n_1276_, v___f_1281_);
lean_dec(v_n_1276_);
return v___x_1282_;
}
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__3___boxed(lean_object* v_S_1283_, lean_object* v_inst_1284_, lean_object* v_a_1285_, lean_object* v_a_1286_, lean_object* v_n_1287_, lean_object* v_a_1288_){
_start:
{
uint8_t v_res_1289_; lean_object* v_r_1290_; 
v_res_1289_ = lp_model_Strip_instDecidableTacoFlatFin___lam__3(v_S_1283_, v_inst_1284_, v_a_1285_, v_a_1286_, v_n_1287_, v_a_1288_);
v_r_1290_ = lean_box(v_res_1289_);
return v_r_1290_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__4(lean_object* v_S_1291_, lean_object* v_inst_1292_, lean_object* v_a_1293_, lean_object* v_n_1294_, lean_object* v_a_1295_){
_start:
{
lean_object* v___f_1296_; uint8_t v___x_1297_; 
v___f_1296_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoFlatFin___lam__3___boxed), 6, 5);
lean_closure_set(v___f_1296_, 0, v_S_1291_);
lean_closure_set(v___f_1296_, 1, v_inst_1292_);
lean_closure_set(v___f_1296_, 2, v_a_1293_);
lean_closure_set(v___f_1296_, 3, v_a_1295_);
lean_closure_set(v___f_1296_, 4, v_n_1294_);
v___x_1297_ = lp_model_Strip_instDecidableForallOfDecidablePredGerm___redArg(v___f_1296_);
return v___x_1297_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__4___boxed(lean_object* v_S_1298_, lean_object* v_inst_1299_, lean_object* v_a_1300_, lean_object* v_n_1301_, lean_object* v_a_1302_){
_start:
{
uint8_t v_res_1303_; lean_object* v_r_1304_; 
v_res_1303_ = lp_model_Strip_instDecidableTacoFlatFin___lam__4(v_S_1298_, v_inst_1299_, v_a_1300_, v_n_1301_, v_a_1302_);
v_r_1304_ = lean_box(v_res_1303_);
return v_r_1304_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin___lam__5(lean_object* v_S_1305_, lean_object* v_inst_1306_, lean_object* v_n_1307_, lean_object* v_a_1308_){
_start:
{
lean_object* v___f_1309_; uint8_t v___x_1310_; 
lean_inc(v_n_1307_);
v___f_1309_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoFlatFin___lam__4___boxed), 5, 4);
lean_closure_set(v___f_1309_, 0, v_S_1305_);
lean_closure_set(v___f_1309_, 1, v_inst_1306_);
lean_closure_set(v___f_1309_, 2, v_a_1308_);
lean_closure_set(v___f_1309_, 3, v_n_1307_);
v___x_1310_ = l_Nat_decidableForallFin___redArg(v_n_1307_, v___f_1309_);
lean_dec(v_n_1307_);
return v___x_1310_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___lam__5___boxed(lean_object* v_S_1311_, lean_object* v_inst_1312_, lean_object* v_n_1313_, lean_object* v_a_1314_){
_start:
{
uint8_t v_res_1315_; lean_object* v_r_1316_; 
v_res_1315_ = lp_model_Strip_instDecidableTacoFlatFin___lam__5(v_S_1311_, v_inst_1312_, v_n_1313_, v_a_1314_);
v_r_1316_ = lean_box(v_res_1315_);
return v_r_1316_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableTacoFlatFin(lean_object* v_n_1317_, lean_object* v_S_1318_, lean_object* v_inst_1319_){
_start:
{
lean_object* v___f_1320_; uint8_t v___x_1321_; 
lean_inc(v_n_1317_);
v___f_1320_ = lean_alloc_closure((void*)(lp_model_Strip_instDecidableTacoFlatFin___lam__5___boxed), 4, 3);
lean_closure_set(v___f_1320_, 0, v_S_1318_);
lean_closure_set(v___f_1320_, 1, v_inst_1319_);
lean_closure_set(v___f_1320_, 2, v_n_1317_);
v___x_1321_ = l_Nat_decidableForallFin___redArg(v_n_1317_, v___f_1320_);
lean_dec(v_n_1317_);
return v___x_1321_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableTacoFlatFin___boxed(lean_object* v_n_1322_, lean_object* v_S_1323_, lean_object* v_inst_1324_){
_start:
{
uint8_t v_res_1325_; lean_object* v_r_1326_; 
v_res_1325_ = lp_model_Strip_instDecidableTacoFlatFin(v_n_1322_, v_S_1323_, v_inst_1324_);
v_r_1326_ = lean_box(v_res_1325_);
return v_r_1326_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatBefore___aux__1(lean_object* v_A_1327_, lean_object* v_q_1328_){
_start:
{
uint8_t v___x_1329_; 
v___x_1329_ = lp_model_Strip_instDecidableWhole(v_A_1327_, v_q_1328_);
return v___x_1329_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatBefore___aux__1___boxed(lean_object* v_A_1330_, lean_object* v_q_1331_){
_start:
{
uint8_t v_res_1332_; lean_object* v_r_1333_; 
v_res_1332_ = lp_model_Strip_instDecidableMemFinOfNatNatBefore___aux__1(v_A_1330_, v_q_1331_);
lean_dec_ref(v_q_1331_);
v_r_1333_ = lean_box(v_res_1332_);
return v_r_1333_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatBefore(lean_object* v_A_1334_, lean_object* v_q_1335_){
_start:
{
uint8_t v___x_1336_; 
v___x_1336_ = lp_model_Strip_instDecidableWhole(v_A_1334_, v_q_1335_);
return v___x_1336_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatBefore___boxed(lean_object* v_A_1337_, lean_object* v_q_1338_){
_start:
{
uint8_t v_res_1339_; lean_object* v_r_1340_; 
v_res_1339_ = lp_model_Strip_instDecidableMemFinOfNatNatBefore(v_A_1337_, v_q_1338_);
lean_dec_ref(v_q_1338_);
v_r_1340_ = lean_box(v_res_1339_);
return v_r_1340_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatAfter___aux__1(lean_object* v_A_1341_, lean_object* v_q_1342_){
_start:
{
uint8_t v___x_1343_; 
v___x_1343_ = lp_model_Strip_instDecidableCut(v_A_1341_, v_q_1342_);
return v___x_1343_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatAfter___aux__1___boxed(lean_object* v_A_1344_, lean_object* v_q_1345_){
_start:
{
uint8_t v_res_1346_; lean_object* v_r_1347_; 
v_res_1346_ = lp_model_Strip_instDecidableMemFinOfNatNatAfter___aux__1(v_A_1344_, v_q_1345_);
lean_dec_ref(v_q_1345_);
v_r_1347_ = lean_box(v_res_1346_);
return v_r_1347_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatAfter(lean_object* v_A_1348_, lean_object* v_q_1349_){
_start:
{
uint8_t v___x_1350_; 
v___x_1350_ = lp_model_Strip_instDecidableCut(v_A_1348_, v_q_1349_);
return v___x_1350_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatAfter___boxed(lean_object* v_A_1351_, lean_object* v_q_1352_){
_start:
{
uint8_t v_res_1353_; lean_object* v_r_1354_; 
v_res_1353_ = lp_model_Strip_instDecidableMemFinOfNatNatAfter(v_A_1351_, v_q_1352_);
lean_dec_ref(v_q_1352_);
v_r_1354_ = lean_box(v_res_1353_);
return v_r_1354_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_folded___lam__0(lean_object* v_A_1364_, lean_object* v_B_1365_){
_start:
{
lean_object* v___x_1366_; lean_object* v___x_1367_; lean_object* v___x_1368_; uint8_t v___x_1369_; 
v___x_1366_ = ((lean_object*)(lp_model_Strip_folded___lam__0___closed__2));
v___x_1367_ = l_List_get___redArg(v___x_1366_, v_B_1365_);
v___x_1368_ = l_List_get___redArg(v___x_1366_, v_A_1364_);
v___x_1369_ = lean_nat_dec_lt(v___x_1367_, v___x_1368_);
lean_dec(v___x_1368_);
lean_dec(v___x_1367_);
return v___x_1369_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_folded___lam__0___boxed(lean_object* v_A_1370_, lean_object* v_B_1371_){
_start:
{
uint8_t v_res_1372_; lean_object* v_r_1373_; 
v_res_1372_ = lp_model_Strip_folded___lam__0(v_A_1370_, v_B_1371_);
v_r_1373_ = lean_box(v_res_1372_);
return v_r_1373_;
}
}
static lean_object* _init_lp_model_Strip_folded(void){
_start:
{
lean_object* v___x_1375_; lean_object* v_iso_1376_; lean_object* v___f_1377_; lean_object* v___x_1378_; 
v___x_1375_ = ((lean_object*)(lp_model_Strip_before));
v_iso_1376_ = lean_ctor_get(v___x_1375_, 0);
v___f_1377_ = ((lean_object*)(lp_model_Strip_folded___closed__0));
lean_inc(v_iso_1376_);
v___x_1378_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1378_, 0, v_iso_1376_);
lean_ctor_set(v___x_1378_, 1, v___f_1377_);
return v___x_1378_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatFolded___aux__1(lean_object* v_A_1379_, lean_object* v_q_1380_){
_start:
{
uint8_t v___x_1381_; 
v___x_1381_ = lp_model_Strip_instDecidableWhole(v_A_1379_, v_q_1380_);
return v___x_1381_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatFolded___aux__1___boxed(lean_object* v_A_1382_, lean_object* v_q_1383_){
_start:
{
uint8_t v_res_1384_; lean_object* v_r_1385_; 
v_res_1384_ = lp_model_Strip_instDecidableMemFinOfNatNatFolded___aux__1(v_A_1382_, v_q_1383_);
lean_dec_ref(v_q_1383_);
v_r_1385_ = lean_box(v_res_1384_);
return v_r_1385_;
}
}
LEAN_EXPORT uint8_t lp_model_Strip_instDecidableMemFinOfNatNatFolded(lean_object* v_A_1386_, lean_object* v_q_1387_){
_start:
{
uint8_t v___x_1388_; 
v___x_1388_ = lp_model_Strip_instDecidableWhole(v_A_1386_, v_q_1387_);
return v___x_1388_;
}
}
LEAN_EXPORT lean_object* lp_model_Strip_instDecidableMemFinOfNatNatFolded___boxed(lean_object* v_A_1389_, lean_object* v_q_1390_){
_start:
{
uint8_t v_res_1391_; lean_object* v_r_1392_; 
v_res_1391_ = lp_model_Strip_instDecidableMemFinOfNatNatFolded(v_A_1389_, v_q_1390_);
lean_dec_ref(v_q_1390_);
v_r_1392_ = lean_box(v_res_1391_);
return v_r_1392_;
}
}
lean_object* initialize_Init(uint8_t builtin);
lean_object* initialize_Init(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_model_Model_Split(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
lp_model_Strip_folded = _init_lp_model_Strip_folded();
lean_mark_persistent(lp_model_Strip_folded);
return lean_io_result_mk_ok(lean_box(0));
}
#ifdef __cplusplus
}
#endif
