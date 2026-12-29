/**
 * Definitions of hardware descriptions in Daiku. This file does not exist in the original serve-d.
 *
 * A definition which describes hardware has the additional attribute `hardware`. It contains the role,
 * which is also the first word of the detail text, for example `output register UInt!8`:
 * ---
 * @component class Counter        // component
 * {
 *     @port struct                // ports
 *     {
 *         @input Bool enable;     // input
 *         @output Bool full;      // output
 *         @output @reg Bool on;   // output register
 *     }
 *     @reg Bool state;            // register
 * }
 * ---
 */
module workspaced.com.hardware;

import dparse.ast;
import dparse.lexer : tok;
import workspaced.dparseext;
import workspaced.com.dscanner;
import workspaced.com.index;

/// Remember the role which is given by an attribute such as `@input`.
void pushRole(ref Context context, const AtAttribute attribute)
{
	const current = context.role;
	switch (attribute.identifier.text)
	{
	case "component":
	case "input":
		context.pushRole(attribute.identifier.text);
		break;
	case "port":
		context.pushRole("ports");
		break;
	case "output":
		context.pushRole(current == "register" ? "output register" : "output");
		break;
	case "reg":
		context.pushRole(current == "output" ? "output register" : "register");
		break;
	default:
	}
}

private void pushRole(ref Context context, string role)
{
	context.pushMetadata("hardware", role, true);
}

private string role(ref const Context context)
{
	return context.getMetadata("hardware");
}

/// Add the role to a definition. The members of a component do not have the role of the component.
void addRole(ref DefinitionElement definition, ref const Context context)
{
	const role = context.role;
	char type;
	switch (role)
	{
	case "component":
		type = 'c';
		break;
	case "ports":
		type = 's';
		break;
	case "input":
	case "output":
	case "register":
	case "output register":
		type = 'v';
		break;
	default:
		return;
	}
	if (definition.type != type)
		return;

	definition.attributes["hardware"] = role;
	const typeName = type == 'v' ? definition.attributes.get("detail", null) : null;
	definition.attributes["detail"] = typeName.length ? role ~ " " ~ typeName : role;
}

/// Extension of the class `DefinitionFinder`.
mixin template HardwareDefinitions()
{
	/// Add the struct without a name which contains the ports. Returns false for all others.
	private bool visitPorts(const StructDeclaration dec)
	{
		if (context.getMetadata("hardware") != "ports")
			return false;
		definitions ~= context.makeDefinition('s', "port", dec.tokens[0].line, dec.safeRange);

		mixin(SaveContext);
		context.pushMetadata("struct", "port");
		dec.accept(this);
		return true;
	}
}
