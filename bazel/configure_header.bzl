"""Pure-Bazel CMake configure_file() replacement without depending on CMake or Python."""

def _configure_header_impl(ctx):
    out = ctx.outputs.out
    values_file = ctx.actions.declare_file(ctx.label.name + ".values")
    lines = []
    for k, v in ctx.attr.values.items():
        lines.append("{} {}\n{}{}\n".format(len(k), len(v), k, v))
    ctx.actions.write(output = values_file, content = "".join(lines))

    args = ctx.actions.args()
    args.add("--template", ctx.file.template)
    args.add("--output", out)
    args.add("--values-file", values_file)
    if ctx.attr.at_only:
        args.add("--at-only")

    ctx.actions.run(
        executable = ctx.executable._tool,
        arguments = [args],
        inputs = [ctx.file.template, values_file],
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
            default = Label("//bazel:configure_header_tool"),
            executable = True,
            cfg = "exec",
        ),
    },
)
