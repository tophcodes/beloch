// Lean compiler output
// Module: Model.Invariance
// Imports: public import Init public meta import Init public import Model.Split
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
LEAN_EXPORT lean_object* lp_model_State_overlay___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_State_overlay___redArg___lam__1(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_overlay___redArg___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_overlay___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_overlay(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_overlay___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_net___redArg___lam__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t lp_model_State_net___redArg___lam__1(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_net___redArg___lam__1___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_net___redArg(lean_object*);
LEAN_EXPORT lean_object* lp_model_State_net(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_net___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lp_model_State_overlay___redArg___lam__0(lean_object* v_S_1_, lean_object* v_p_2_, lean_object* v_x_3_, lean_object* v___y_4_){
_start:
{
lean_object* v_iso_5_; lean_object* v_fst_6_; lean_object* v___x_7_; lean_object* v___x_8_; 
v_iso_5_ = lean_ctor_get(v_S_1_, 0);
lean_inc(v_iso_5_);
lean_dec_ref(v_S_1_);
v_fst_6_ = lean_ctor_get(v_x_3_, 0);
lean_inc(v_fst_6_);
lean_dec_ref(v_x_3_);
v___x_7_ = lean_apply_1(v_p_2_, v_fst_6_);
v___x_8_ = lean_apply_2(v_iso_5_, v___x_7_, v___y_4_);
return v___x_8_;
}
}
LEAN_EXPORT uint8_t lp_model_State_overlay___redArg___lam__1(lean_object* v_S_9_, lean_object* v_p_10_, lean_object* v_x_11_, lean_object* v_y_12_){
_start:
{
lean_object* v_lam_13_; lean_object* v_fst_14_; lean_object* v_fst_15_; lean_object* v___x_16_; lean_object* v___x_17_; lean_object* v___x_18_; uint8_t v___x_19_; 
v_lam_13_ = lean_ctor_get(v_S_9_, 1);
lean_inc_ref(v_lam_13_);
lean_dec_ref(v_S_9_);
v_fst_14_ = lean_ctor_get(v_x_11_, 0);
lean_inc(v_fst_14_);
lean_dec_ref(v_x_11_);
v_fst_15_ = lean_ctor_get(v_y_12_, 0);
lean_inc(v_fst_15_);
lean_dec_ref(v_y_12_);
lean_inc(v_p_10_);
v___x_16_ = lean_apply_1(v_p_10_, v_fst_14_);
v___x_17_ = lean_apply_1(v_p_10_, v_fst_15_);
v___x_18_ = lean_apply_2(v_lam_13_, v___x_16_, v___x_17_);
v___x_19_ = lean_unbox(v___x_18_);
return v___x_19_;
}
}
LEAN_EXPORT lean_object* lp_model_State_overlay___redArg___lam__1___boxed(lean_object* v_S_20_, lean_object* v_p_21_, lean_object* v_x_22_, lean_object* v_y_23_){
_start:
{
uint8_t v_res_24_; lean_object* v_r_25_; 
v_res_24_ = lp_model_State_overlay___redArg___lam__1(v_S_20_, v_p_21_, v_x_22_, v_y_23_);
v_r_25_ = lean_box(v_res_24_);
return v_r_25_;
}
}
LEAN_EXPORT lean_object* lp_model_State_overlay___redArg(lean_object* v_S_26_, lean_object* v_p_27_){
_start:
{
lean_object* v___f_28_; lean_object* v___f_29_; lean_object* v___x_30_; 
lean_inc(v_p_27_);
lean_inc_ref(v_S_26_);
v___f_28_ = lean_alloc_closure((void*)(lp_model_State_overlay___redArg___lam__0), 4, 2);
lean_closure_set(v___f_28_, 0, v_S_26_);
lean_closure_set(v___f_28_, 1, v_p_27_);
v___f_29_ = lean_alloc_closure((void*)(lp_model_State_overlay___redArg___lam__1___boxed), 4, 2);
lean_closure_set(v___f_29_, 0, v_S_26_);
lean_closure_set(v___f_29_, 1, v_p_27_);
v___x_30_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_30_, 0, v___f_28_);
lean_ctor_set(v___x_30_, 1, v___f_29_);
return v___x_30_;
}
}
LEAN_EXPORT lean_object* lp_model_State_overlay(lean_object* v_G_31_, lean_object* v_F_32_, lean_object* v_F_u2081_33_, lean_object* v_F_u2082_34_, lean_object* v_S_35_, lean_object* v_S_u2081_36_, lean_object* v_S_u2082_37_, lean_object* v_p_38_, lean_object* v_R_u2081_39_, lean_object* v_r_40_){
_start:
{
lean_object* v___x_41_; 
v___x_41_ = lp_model_State_overlay___redArg(v_S_35_, v_p_38_);
return v___x_41_;
}
}
LEAN_EXPORT lean_object* lp_model_State_overlay___boxed(lean_object* v_G_42_, lean_object* v_F_43_, lean_object* v_F_u2081_44_, lean_object* v_F_u2082_45_, lean_object* v_S_46_, lean_object* v_S_u2081_47_, lean_object* v_S_u2082_48_, lean_object* v_p_49_, lean_object* v_R_u2081_50_, lean_object* v_r_51_){
_start:
{
lean_object* v_res_52_; 
v_res_52_ = lp_model_State_overlay(v_G_42_, v_F_43_, v_F_u2081_44_, v_F_u2082_45_, v_S_46_, v_S_u2081_47_, v_S_u2082_48_, v_p_49_, v_R_u2081_50_, v_r_51_);
lean_dec(v_r_51_);
lean_dec_ref(v_S_u2082_48_);
lean_dec_ref(v_S_u2081_47_);
lean_dec_ref(v_G_42_);
return v_res_52_;
}
}
LEAN_EXPORT lean_object* lp_model_State_net___redArg___lam__0(lean_object* v_S_53_, lean_object* v_x_54_, lean_object* v___y_55_){
_start:
{
lean_object* v_iso_56_; lean_object* v_fst_57_; lean_object* v___x_58_; 
v_iso_56_ = lean_ctor_get(v_S_53_, 0);
lean_inc(v_iso_56_);
lean_dec_ref(v_S_53_);
v_fst_57_ = lean_ctor_get(v_x_54_, 0);
lean_inc(v_fst_57_);
lean_dec_ref(v_x_54_);
v___x_58_ = lean_apply_2(v_iso_56_, v_fst_57_, v___y_55_);
return v___x_58_;
}
}
LEAN_EXPORT uint8_t lp_model_State_net___redArg___lam__1(lean_object* v_S_59_, lean_object* v_x_60_, lean_object* v_y_61_){
_start:
{
lean_object* v_lam_62_; lean_object* v_fst_63_; lean_object* v_fst_64_; lean_object* v___x_65_; uint8_t v___x_66_; 
v_lam_62_ = lean_ctor_get(v_S_59_, 1);
lean_inc_ref(v_lam_62_);
lean_dec_ref(v_S_59_);
v_fst_63_ = lean_ctor_get(v_x_60_, 0);
lean_inc(v_fst_63_);
lean_dec_ref(v_x_60_);
v_fst_64_ = lean_ctor_get(v_y_61_, 0);
lean_inc(v_fst_64_);
lean_dec_ref(v_y_61_);
v___x_65_ = lean_apply_2(v_lam_62_, v_fst_63_, v_fst_64_);
v___x_66_ = lean_unbox(v___x_65_);
return v___x_66_;
}
}
LEAN_EXPORT lean_object* lp_model_State_net___redArg___lam__1___boxed(lean_object* v_S_67_, lean_object* v_x_68_, lean_object* v_y_69_){
_start:
{
uint8_t v_res_70_; lean_object* v_r_71_; 
v_res_70_ = lp_model_State_net___redArg___lam__1(v_S_67_, v_x_68_, v_y_69_);
v_r_71_ = lean_box(v_res_70_);
return v_r_71_;
}
}
LEAN_EXPORT lean_object* lp_model_State_net___redArg(lean_object* v_S_72_){
_start:
{
lean_object* v___f_73_; lean_object* v___f_74_; lean_object* v___x_75_; 
lean_inc_ref(v_S_72_);
v___f_73_ = lean_alloc_closure((void*)(lp_model_State_net___redArg___lam__0), 3, 1);
lean_closure_set(v___f_73_, 0, v_S_72_);
v___f_74_ = lean_alloc_closure((void*)(lp_model_State_net___redArg___lam__1___boxed), 3, 1);
lean_closure_set(v___f_74_, 0, v_S_72_);
v___x_75_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_75_, 0, v___f_73_);
lean_ctor_set(v___x_75_, 1, v___f_74_);
return v___x_75_;
}
}
LEAN_EXPORT lean_object* lp_model_State_net(lean_object* v_G_76_, lean_object* v_F_77_, lean_object* v_K_78_, lean_object* v_S_79_, lean_object* v_cell_80_){
_start:
{
lean_object* v___x_81_; 
v___x_81_ = lp_model_State_net___redArg(v_S_79_);
return v___x_81_;
}
}
LEAN_EXPORT lean_object* lp_model_State_net___boxed(lean_object* v_G_82_, lean_object* v_F_83_, lean_object* v_K_84_, lean_object* v_S_85_, lean_object* v_cell_86_){
_start:
{
lean_object* v_res_87_; 
v_res_87_ = lp_model_State_net(v_G_82_, v_F_83_, v_K_84_, v_S_85_, v_cell_86_);
lean_dec(v_cell_86_);
lean_dec_ref(v_G_82_);
return v_res_87_;
}
}
lean_object* initialize_Init(uint8_t builtin);
lean_object* initialize_Init(uint8_t builtin);
lean_object* initialize_model_Model_Split(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_model_Model_Invariance(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_model_Model_Split(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
#ifdef __cplusplus
}
#endif
