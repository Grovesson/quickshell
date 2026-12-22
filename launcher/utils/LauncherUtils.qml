import QtQuick
import QtCore as Core
import Quickshell
import "EmojiData.js" as EmojiData

Scope {
    id: utils

    Core.Settings {
        id: usage
        category: "SpotlightLauncher"
        property string countsJson: "{}"
    }

    readonly property var launchCounts: {
        try {
            return Object.assign(Object.create(null), JSON.parse(usage.countsJson));
        } catch (error) {
            return Object.create(null);
        }
    }

    readonly property var applications: {
        const apps = [...DesktopEntries.applications.values];
        return apps.filter(app => app.name && !app.noDisplay);
    }

    readonly property var alphabeticalApplications: [...applications].sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase()))

    function search(query: string): var {
        const q = query.trim().toLowerCase();
        if (q === "*" || (!q && query.length > 0))
            return utils.alphabeticalApplications;
        if (!q)
            return [];

        const counts = utils.launchCounts;

        return utils.applications.map(app => ({
                    app: app,
                    rank: utils.rank(app, q)
                })).filter(result => result.rank >= 0).sort((a, b) => {
            const usageA = counts[a.app.id] || 0;
            const usageB = counts[b.app.id] || 0;

            return a.rank - b.rank || usageB - usageA || a.app.name.localeCompare(b.app.name);
        }).map(result => result.app);
    }

    function rank(app: DesktopEntry, query: string): int {
        const name = app.name.toLowerCase();

        if (name === query)
            return 0;
        if (name.startsWith(query))
            return 1;
        if (name.split(/[\s_-]+/).some(word => word.startsWith(query)))
            return 2;
        if (name.includes(query))
            return 3;

        const fields = [app.comment || "", (app.keywords || []).join(" "), (app.categories || []).join(" ")];

        return fields.some(field => field.toLowerCase().includes(query)) ? 4 : -1;
    }

    function launch(app: DesktopEntry): void {
        app.execute();

        const counts = Object.assign(Object.create(null), utils.launchCounts);
        counts[app.id] = (counts[app.id] || 0) + 1;
        usage.countsJson = JSON.stringify(counts);
    }
    function searchEmoji(query: string): var {
        const terms = query.toLowerCase().trim().split(/\s+/).filter(Boolean);

        if (!terms.length)
            return EmojiData.items;

        return EmojiData.items.filter(item => {
            const name = item.name.toLowerCase();
            return terms.every(term => name.includes(term) || item.glyph.includes(term));
        });
    }

    function calculate(expression: string): var {
        const source = expression.trim();
        const row = {
            glyph: "=",
            name: "Type an expression, e.g. 2*(3+4)",
            copyText: ""
        };

        if (!source)
            return row;

        if (source.length > 256) {
            row.name = "Expression is too long";
            return row;
        }

        const tokens = source.match(/(?:\d+(?:\.\d*)?|\.\d+)(?:e[+-]?\d+)?|\S/gi);
        const precedence = {
            "+": 1,
            "-": 1,
            "*": 2,
            "/": 2,
            "^": 4
        };
        let pos = 0;

        function parse(minPrecedence) {
            const token = tokens[pos++];
            let value;

            if (token === "+" || token === "-") {
                value = parse(3);
                if (token === "-")
                    value = -value;
            } else if (token === "(") {
                value = parse(1);
                if (tokens[pos++] !== ")")
                    throw new Error("Expected a closing parenthesis");
            } else {
                value = Number(token);
                if (!Number.isFinite(value))
                    throw new Error("Expected a number or parentheses");
            }

            while (true) {
                const op = tokens[pos];
                const priority = precedence[op] || 0;
                if (priority < minPrecedence)
                    return value;

                ++pos;
                const rhs = parse(priority + (op === "^" ? 0 : 1));

                switch (op) {
                case "+":
                    value += rhs;
                    break;
                case "-":
                    value -= rhs;
                    break;
                case "*":
                    value *= rhs;
                    break;
                case "/":
                    if (rhs === 0)
                        throw new Error("Division by zero");
                    value /= rhs;
                    break;
                case "^":
                    value = Math.pow(value, rhs);
                    break;
                }

                if (!Number.isFinite(value))
                    throw new Error("Result is not finite");
            }
        }

        try {
            const value = parse(1);
            if (pos !== tokens.length)
                throw new Error("Unexpected input: " + tokens[pos]);

            row.copyText = String(value);
            row.name = row.copyText + "  ·  Enter to copy";
        } catch (error) {
            row.name = error.message;
        }

        return row;
    }
}
