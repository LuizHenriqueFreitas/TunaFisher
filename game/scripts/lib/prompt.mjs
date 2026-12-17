// Terminal questions for the scripts a contributor runs without an AI agent
// (contribute.mjs without arguments and finish-contributor.mjs). Only built-in Node modules.
// Reads line by line through the readline iterator, which works the same with a keyboard and
// with redirected input (rl.question loses the lines that arrive before the question).
import { createInterface } from "node:readline";

let lines = null;

function nextLine() {
    if (lines === null) {
        const rl = createInterface({ input: process.stdin, terminal: Boolean(process.stdin.isTTY) });
        lines = rl[Symbol.asyncIterator]();
    }
    return lines.next().then(({ value, done }) => (done ? "" : value.trim()));
}

/** Asks a question and returns the answer (trimmed). An empty answer becomes `fallback`. */
export async function ask(question, fallback = "") {
    const hint = fallback ? ` [${fallback}]` : "";
    process.stdout.write(`${question}${hint}: `);
    const answer = await nextLine();
    return answer === "" ? fallback : answer;
}

/** Asks until the answer is not empty. */
export async function askRequired(question) {
    for (;;) {
        const answer = await ask(question);
        if (answer !== "") {
            return answer;
        }
        console.log("  (an answer is required)");
    }
}

/** Reads several items, one per line, until an empty line. */
export async function askList(question) {
    console.log(`${question} (one per line; an empty line ends)`);
    const items = [];
    for (;;) {
        process.stdout.write("  - ");
        const item = await nextLine();
        if (item === "") {
            return items;
        }
        items.push(item);
    }
}

/** Yes/no question. Enter means `fallback`. */
export async function confirm(question, fallback = true) {
    const answer = (await ask(`${question} (${fallback ? "Y/n" : "y/N"})`)).toLowerCase();
    if (answer === "") {
        return fallback;
    }
    // "s" (sim) is still accepted for those who answer in Portuguese.
    return answer.startsWith("y") || answer.startsWith("s");
}

/** Choice from a numbered list; returns the chosen value. */
export async function choose(question, options) {
    console.log(question);
    options.forEach(({ label }, index) => console.log(`  ${index + 1}. ${label}`));
    for (;;) {
        const answer = Number(await ask("Number"));
        if (Number.isInteger(answer) && answer >= 1 && answer <= options.length) {
            return options[answer - 1].value;
        }
        console.log(`  (choose a number from 1 to ${options.length})`);
    }
}

/** Text in kebab-case without accents: "Fix the double jump!" -> "fix-the-double-jump". */
export function slug(text) {
    return text
        .normalize("NFD")
        .replace(/[̀-ͯ]/g, "")
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "");
}

/** Stops reading the keyboard so the process can exit. */
export function closeInput() {
    if (lines !== null) {
        process.stdin.destroy();
    }
}
