// Lean compiler output
// Module: Model.Sector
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
LEAN_EXPORT lean_object* lp_model_Sector_opp___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Sector_opp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_HalfPlane_other___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_HalfPlane_other(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_Sector_opp___redArg(lean_object* v_inst_1_, lean_object* v_q_2_){
_start:
{
lean_object* v_toCommRing_3_; lean_object* v_px_4_; lean_object* v_py_5_; lean_object* v_ux_6_; lean_object* v_uy_7_; lean_object* v_nx_8_; lean_object* v_ny_9_; lean_object* v___x_11_; uint8_t v_isShared_12_; uint8_t v_isSharedCheck_19_; 
v_toCommRing_3_ = lean_ctor_get(v_inst_1_, 0);
lean_inc_ref(v_toCommRing_3_);
lean_dec_ref(v_inst_1_);
v_px_4_ = lean_ctor_get(v_q_2_, 0);
v_py_5_ = lean_ctor_get(v_q_2_, 1);
v_ux_6_ = lean_ctor_get(v_q_2_, 2);
v_uy_7_ = lean_ctor_get(v_q_2_, 3);
v_nx_8_ = lean_ctor_get(v_q_2_, 4);
v_ny_9_ = lean_ctor_get(v_q_2_, 5);
v_isSharedCheck_19_ = !lean_is_exclusive(v_q_2_);
if (v_isSharedCheck_19_ == 0)
{
v___x_11_ = v_q_2_;
v_isShared_12_ = v_isSharedCheck_19_;
goto v_resetjp_10_;
}
else
{
lean_inc(v_ny_9_);
lean_inc(v_nx_8_);
lean_inc(v_uy_7_);
lean_inc(v_ux_6_);
lean_inc(v_py_5_);
lean_inc(v_px_4_);
lean_dec(v_q_2_);
v___x_11_ = lean_box(0);
v_isShared_12_ = v_isSharedCheck_19_;
goto v_resetjp_10_;
}
v_resetjp_10_:
{
lean_object* v_toNeg_13_; lean_object* v___x_14_; lean_object* v___x_15_; lean_object* v___x_17_; 
v_toNeg_13_ = lean_ctor_get(v_toCommRing_3_, 1);
lean_inc_n(v_toNeg_13_, 2);
lean_dec_ref(v_toCommRing_3_);
v___x_14_ = lean_apply_1(v_toNeg_13_, v_nx_8_);
v___x_15_ = lean_apply_1(v_toNeg_13_, v_ny_9_);
if (v_isShared_12_ == 0)
{
lean_ctor_set(v___x_11_, 5, v___x_15_);
lean_ctor_set(v___x_11_, 4, v___x_14_);
v___x_17_ = v___x_11_;
goto v_reusejp_16_;
}
else
{
lean_object* v_reuseFailAlloc_18_; 
v_reuseFailAlloc_18_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_18_, 0, v_px_4_);
lean_ctor_set(v_reuseFailAlloc_18_, 1, v_py_5_);
lean_ctor_set(v_reuseFailAlloc_18_, 2, v_ux_6_);
lean_ctor_set(v_reuseFailAlloc_18_, 3, v_uy_7_);
lean_ctor_set(v_reuseFailAlloc_18_, 4, v___x_14_);
lean_ctor_set(v_reuseFailAlloc_18_, 5, v___x_15_);
v___x_17_ = v_reuseFailAlloc_18_;
goto v_reusejp_16_;
}
v_reusejp_16_:
{
return v___x_17_;
}
}
}
}
LEAN_EXPORT lean_object* lp_model_Sector_opp(lean_object* v_K_20_, lean_object* v_inst_21_, lean_object* v_inst_22_, lean_object* v_inst_23_, lean_object* v_inst_24_, lean_object* v_inst_25_, lean_object* v_inst_26_, lean_object* v_q_27_){
_start:
{
lean_object* v___x_28_; 
v___x_28_ = lp_model_Sector_opp___redArg(v_inst_21_, v_q_27_);
return v___x_28_;
}
}
LEAN_EXPORT lean_object* lp_model_HalfPlane_other___redArg(lean_object* v_inst_29_, lean_object* v_h_30_){
_start:
{
lean_object* v_toCommRing_31_; lean_object* v_toNeg_32_; lean_object* v_a_33_; lean_object* v_b_34_; lean_object* v_c_35_; lean_object* v___x_37_; uint8_t v_isShared_38_; uint8_t v_isSharedCheck_45_; 
v_toCommRing_31_ = lean_ctor_get(v_inst_29_, 0);
lean_inc_ref(v_toCommRing_31_);
lean_dec_ref(v_inst_29_);
v_toNeg_32_ = lean_ctor_get(v_toCommRing_31_, 1);
lean_inc(v_toNeg_32_);
lean_dec_ref(v_toCommRing_31_);
v_a_33_ = lean_ctor_get(v_h_30_, 0);
v_b_34_ = lean_ctor_get(v_h_30_, 1);
v_c_35_ = lean_ctor_get(v_h_30_, 2);
v_isSharedCheck_45_ = !lean_is_exclusive(v_h_30_);
if (v_isSharedCheck_45_ == 0)
{
v___x_37_ = v_h_30_;
v_isShared_38_ = v_isSharedCheck_45_;
goto v_resetjp_36_;
}
else
{
lean_inc(v_c_35_);
lean_inc(v_b_34_);
lean_inc(v_a_33_);
lean_dec(v_h_30_);
v___x_37_ = lean_box(0);
v_isShared_38_ = v_isSharedCheck_45_;
goto v_resetjp_36_;
}
v_resetjp_36_:
{
lean_object* v___x_39_; lean_object* v___x_40_; lean_object* v___x_41_; lean_object* v___x_43_; 
lean_inc_n(v_toNeg_32_, 2);
v___x_39_ = lean_apply_1(v_toNeg_32_, v_a_33_);
v___x_40_ = lean_apply_1(v_toNeg_32_, v_b_34_);
v___x_41_ = lean_apply_1(v_toNeg_32_, v_c_35_);
if (v_isShared_38_ == 0)
{
lean_ctor_set(v___x_37_, 2, v___x_41_);
lean_ctor_set(v___x_37_, 1, v___x_40_);
lean_ctor_set(v___x_37_, 0, v___x_39_);
v___x_43_ = v___x_37_;
goto v_reusejp_42_;
}
else
{
lean_object* v_reuseFailAlloc_44_; 
v_reuseFailAlloc_44_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_44_, 0, v___x_39_);
lean_ctor_set(v_reuseFailAlloc_44_, 1, v___x_40_);
lean_ctor_set(v_reuseFailAlloc_44_, 2, v___x_41_);
v___x_43_ = v_reuseFailAlloc_44_;
goto v_reusejp_42_;
}
v_reusejp_42_:
{
return v___x_43_;
}
}
}
}
LEAN_EXPORT lean_object* lp_model_HalfPlane_other(lean_object* v_K_46_, lean_object* v_inst_47_, lean_object* v_inst_48_, lean_object* v_inst_49_, lean_object* v_inst_50_, lean_object* v_inst_51_, lean_object* v_inst_52_, lean_object* v_h_53_){
_start:
{
lean_object* v___x_54_; 
v___x_54_ = lp_model_HalfPlane_other___redArg(v_inst_47_, v_h_53_);
return v___x_54_;
}
}
lean_object* initialize_Init(uint8_t builtin);
lean_object* initialize_Init(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_model_Model_Sector(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
#ifdef __cplusplus
}
#endif
