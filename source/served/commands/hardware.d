/**
 * Outline of hardware descriptions in Daiku. This file does not exist in the original serve-d.
 */
module served.commands.hardware;

import served.commands.symbol_search : DocumentSymbolInfo;
import served.types;

/**
 * Components and registers have the same icons as other classes and variables. Ports have icons which do not
 * appear for other declarations in the outline.
 *
 * Params:
 *     role = see `workspaced.com.hardware`
 */
SymbolKind convertFromRole(string role)
{
	switch (role)
	{
	case "component":
		return SymbolKind.class_;
	case "ports":
		return SymbolKind.interface_;
	case "input":
	case "output":
	case "output register":
		return SymbolKind.typeParameter;
	case "register":
		return SymbolKind.variable;
	default:
		assert(false, "Unknown role: " ~ role);
	}
}

/**
 * Convert the list of symbols to a tree. A symbol is a child of the symbol which contains its text.
 *
 * The original serve-d searches the parent using its name. This is not sufficient, as every component has
 * a member `port`.
 *
 * Params:
 *     symbols = all symbols of a document. Each symbol is after its parent.
 */
DocumentSymbolInfo[] nestSymbols(DocumentSymbolInfo[] symbols)
{
	return takeChildren(symbols, Position(uint.max, uint.max));
}

private DocumentSymbolInfo[] takeChildren(ref DocumentSymbolInfo[] symbols, Position end)
{
	DocumentSymbolInfo[] children;
	while (symbols.length && symbols[0].range.start < end)
	{
		auto symbol = symbols[0];
		symbols = symbols[1 .. $];
		foreach (child; takeChildren(symbols, symbol.range.end))
			symbol.children ~= child.symbol;
		children ~= symbol;
	}
	return children;
}

unittest
{
	static DocumentSymbolInfo symbol(string name, uint start, uint end)
	{
		DocumentSymbolInfo ret;
		ret.name = name;
		ret.range = TextRange(Position(start), Position(end));
		return ret;
	}

	auto tree = nestSymbols([
		symbol("First", 0, 9), symbol("port", 1, 4), symbol("clk", 2, 3), symbol("state", 5, 6),
		symbol("Second", 10, 19), symbol("port", 11, 14), symbol("enable", 12, 13),
	]);
	assert(tree.length == 2);
	assert(tree[0].children.length == 2);
	assert(tree[0].children[0].children[0].name == "clk");
	assert(tree[0].children[1].name == "state");
	assert(tree[1].children[0].children[0].name == "enable");
}
