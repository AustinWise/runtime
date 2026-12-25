"""Pure-Bazel CMake configure_file() replacement without depending on CMake."""

def _configure_header_impl(ctx):
    out = ctx.outputs.out
    args = ctx.actions.args()
    args.add("--template", ctx.file.template)
    args.add("--output", out)
    args.add("--values-json", json.encode(ctx.attr.values))
    if ctx.attr.at_only:
        args.add("--at-only")

    ctx.actions.run(
        executable = "python3",
        arguments = [ctx.file._tool.path, args],
        inputs = [ctx.file.template, ctx.file._tool],
        outputs = [out],
        mnemonic = "ConfigureHeader",
        progress_message = "Configuring header %{output}",
    )
    return [DefaultInfo(files = depset([out]))]

configure_header = rule(
    implementation = _configure_header_impl,
    attrs = {
        "template": attr.label(
            allow_single_file = True,
            mandatory = True,
            doc = "Template file (e.g. config.h.in).",
        ),
        "out": attr.output(
            mandatory = True,
            doc = "Output header filename.",
        ),
        "values": attr.string_dict(
            default = {},
            doc = "Key-value map for #cmakedefine / #cmakedefine01 / @VAR@ substitution.",
        ),
        "at_only": attr.bool(
            default = False,
            doc = "If True, only substitute @VAR@ (not ${VAR}).",
        ),
        "_tool": attr.label(
            default = Label("//bazel:configure_header.py"),
            allow_single_file = True,
        ),
    },
)
