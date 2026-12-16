"""Tests that manifest_out_transition raises the link level only when a linkage is set."""

load("@bazel_skylib//lib:unittest.bzl", "analysistest", "asserts")
load("@bazel_skylib//rules:common_settings.bzl", "BuildSettingInfo")
load("//build/_transitions:out_transitions.bzl", "manifest_out_transition")

LevelInfo = provider(doc = "Link level a target was configured with.", fields = ["level"])

def _level_probe_impl(ctx):
    return [LevelInfo(level = ctx.attr._level[BuildSettingInfo].value)]

level_probe = rule(
    implementation = _level_probe_impl,
    attrs = {"_level": attr.label(default = "//cfg/library/linkage:level")},
)

def _manifest_holder_impl(ctx):
    return [ctx.attr.manifest[0][LevelInfo]]

manifest_holder = rule(
    implementation = _manifest_holder_impl,
    attrs = {"manifest": attr.label_list(cfg = manifest_out_transition)},
)

def _level_test_impl(ctx):
    env = analysistest.begin(ctx)
    level = analysistest.target_under_test(env)[LevelInfo].level
    asserts.equals(env, ctx.attr.expected, level)
    return analysistest.end(env)

_LINKAGE = "//cfg/library/linkage"

level_none_test = analysistest.make(
    _level_test_impl,
    attrs = {"expected": attr.int()},
)

level_static_test = analysistest.make(
    _level_test_impl,
    attrs = {"expected": attr.int()},
    config_settings = {str(Label(_LINKAGE)): "static"},
)
