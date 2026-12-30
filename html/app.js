const RESOURCE = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'ascend-multicharacter';
const PROBLEM_TIME = 6000;
const MAX_COUNTRIES = 60;

const byId = (id) => document.getElementById(id);
const all = (selector, parent = document) => [...parent.querySelectorAll(selector)];

/** A Lua table without anything in it can arrive as an object. */
const toList = (value) => (Array.isArray(value) ? value : []);

const make = (tag, className, text) => {
    const element = document.createElement(tag);
    if (className) element.className = className;
    if (text !== undefined) element.textContent = text;
    return element;
};

const makeIcon = (name) => {
    const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
    const use = document.createElementNS('http://www.w3.org/2000/svg', 'use');
    use.setAttribute('href', `#icon-${name}`);
    svg.append(use);
    return svg;
};

const formatMoney = (amount) => `$${new Intl.NumberFormat('en-US').format(amount)}`;

const post = async (name, data = {}) => {
    try {
        const response = await fetch(`https://${RESOURCE}/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=utf-8' },
            body: JSON.stringify(data)
        });

        return await response.json();
    } catch {
        return { isDone: false, problem: 'failed' };
    }
};

const state = {
    texts: {},
    countries: null,
    characters: [],
    limit: 0,
    canDelete: false,
    selected: null,
    slot: null,
    gender: null,
    isBusy: false
};

const text = (name) => state.texts[name] ?? name;
const form = byId('register');

const showTexts = () => {
    all('[data-text]').forEach((element) => { element.textContent = text(element.dataset.text); });
    all('[data-title]').forEach((element) => { element.title = text(element.dataset.title); });
    all('[data-placeholder]').forEach((element) => { element.placeholder = text(element.dataset.placeholder); });
};

/** One of the three: 'characters', 'delete' or 'register'. */
const showScreen = (name) => {
    ['characters', 'delete', 'register'].forEach((id) => byId(id).classList.toggle('hidden', id !== name));
};

// What went wrong ---------------------------------------------------------------------------------

let problemTimer;

const hideProblem = () => {
    byId('problem').classList.add('hidden');
    all('.wrong').forEach((element) => element.classList.remove('wrong'));
};

const showProblem = (problem, field) => {
    hideProblem();
    byId('problem-text').textContent = text(problem ?? 'failed');
    byId('problem').classList.remove('hidden');
    if (field) form.querySelector(`[data-field="${field}"]`)?.classList.add('wrong');

    clearTimeout(problemTimer);
    problemTimer = setTimeout(() => byId('problem').classList.add('hidden'), PROBLEM_TIME);
};

/** Asks the game, one thing at a time. */
const run = async (name, data) => {
    if (state.isBusy) return false;

    state.isBusy = true;
    hideProblem();
    byId('characters').classList.add('waiting');
    all('.button').forEach((button) => { button.disabled = true; });
    byId('loading').classList.toggle('hidden', name === 'show');

    const answer = await post(name, data);

    state.isBusy = false;
    byId('characters').classList.remove('waiting');
    all('.button').forEach((button) => { button.disabled = false; });
    byId('loading').classList.add('hidden');

    if (!answer?.isDone) showProblem(answer?.problem, answer?.field);

    return answer?.isDone === true;
};

// The characters ----------------------------------------------------------------------------------

const play = (character) => run('play', { citizenid: character.citizenid });

/** The player looks like the selected character. The game does nothing if they already do. */
const showSelected = () => {
    if (state.selected) run('show', { citizenid: state.selected });
};

const select = (character) => {
    if (state.isBusy || state.selected === character.citizenid) return;

    state.selected = character.citizenid;
    showCharacters();
    showSelected();
};

const askDelete = () => {
    if (state.isBusy) return;

    byId('delete-name').textContent = findSelected().name;
    showScreen('delete');
};

const findSelected = () => state.characters.find((character) => character.citizenid === state.selected);

const makeStat = (icon, value) => {
    const stat = make('div', 'stat');
    stat.append(makeIcon(icon), make('span', '', value));
    return stat;
};

const makeAction = (icon, className, title, onClick) => {
    const button = make('button', `icon-button ${className}`);
    button.title = text(title);
    button.append(makeIcon(icon));
    button.addEventListener('click', (event) => {
        event.stopPropagation();
        onClick();
    });
    return button;
};

const makeCharacter = (character) => {
    const isSelected = character.citizenid === state.selected;
    const card = make('div', isSelected ? 'character selected' : 'character');

    const actions = make('div', 'actions');
    actions.append(makeAction('play', 'play', 'play_button', () => play(character)));
    if (state.canDelete) actions.append(makeAction('delete', 'remove', 'delete_button', askDelete));

    const stats = make('div', 'stats');
    stats.append(
        makeStat('job', character.job),
        makeStat('cash', formatMoney(character.cash)),
        makeStat('bank', formatMoney(character.bank))
    );

    card.append(actions, stats, make('div', 'name', character.name));
    card.addEventListener('click', () => select(character));
    card.addEventListener('dblclick', () => { if (character.citizenid === state.selected) play(character); });
    return card;
};

const makeEmpty = (slot) => {
    const card = make('div', 'character empty', '+');
    card.title = text('create_button');
    card.addEventListener('click', () => openRegister(slot));
    return card;
};

const showCharacters = () => {
    const slots = Math.max(state.limit, ...state.characters.map((character) => character.slot));
    const isFull = state.characters.length >= state.limit;
    const cards = [];

    for (let slot = 1; slot <= slots; slot += 1) {
        const character = state.characters.find((other) => other.slot === slot);

        if (character) cards.push(makeCharacter(character));
        else if (slot <= state.limit && !isFull) cards.push(makeEmpty(slot));
    }

    byId('characters').replaceChildren(...cards);
};

byId('delete-cancel').addEventListener('click', () => showScreen('characters'));

byId('delete-confirm').addEventListener('click', async () => {
    const isDone = await run('delete', { citizenid: state.selected });
    showScreen('characters');
    if (isDone) showSelected();
});

// A new character ---------------------------------------------------------------------------------

const setGender = (gender) => {
    state.gender = gender;
    all('[data-gender]').forEach((button) => button.classList.toggle('selected', button.dataset.gender === gender));
};

const openRegister = (slot) => {
    if (state.isBusy) return;

    state.slot = slot;
    form.reset();
    setGender(null);
    hideProblem();
    showScreen('register');
    form.elements.firstname.focus();
};

const showCountries = () => {
    const search = form.elements.nationality.value.trim().toLowerCase();
    const found = toList(state.countries)
        .filter((country) => country.toLowerCase().includes(search))
        .sort((a, b) => b.toLowerCase().startsWith(search) - a.toLowerCase().startsWith(search))
        .slice(0, search ? MAX_COUNTRIES : undefined);

    byId('countries').replaceChildren(...found.map((country) => {
        const item = make('li', '', country);

        // Before the field loses the keyboard, which closes the list.
        item.addEventListener('mousedown', (event) => {
            event.preventDefault();
            form.elements.nationality.value = country;
            hideCountries();
        });

        return item;
    }));

    byId('countries').classList.toggle('hidden', found.length === 0);
};

const hideCountries = () => byId('countries').classList.add('hidden');

/** The country as it is written in the list, whatever the capitals. */
const readNationality = () => {
    const value = form.elements.nationality.value.trim();
    return toList(state.countries).find((country) => country.toLowerCase() === value.toLowerCase()) ?? value;
};

form.elements.nationality.addEventListener('focus', showCountries);
form.elements.nationality.addEventListener('input', showCountries);
form.elements.nationality.addEventListener('blur', hideCountries);

all('[data-gender]').forEach((button) => {
    button.addEventListener('click', () => setGender(button.dataset.gender));
});

['day', 'month', 'year'].forEach((name, index, names) => {
    const input = form.elements[name];

    input.addEventListener('input', () => {
        input.value = input.value.replace(/\D/g, '');
        if (input.value.length === input.maxLength) form.elements[names[index + 1]]?.focus();
    });
});

byId('register-close').addEventListener('click', () => {
    if (state.isBusy) return;

    hideProblem();
    showScreen('characters');
});

form.addEventListener('submit', (event) => {
    event.preventDefault();

    run('create', {
        slot: state.slot,
        form: {
            firstname: form.elements.firstname.value,
            lastname: form.elements.lastname.value,
            nationality: readNationality(),
            gender: state.gender,
            birthdate: {
                day: form.elements.day.value,
                month: form.elements.month.value,
                year: form.elements.year.value
            }
        }
    });
});

// Messages of the game ----------------------------------------------------------------------------

const actions = {
    characters: ({ data, texts, countries }) => {
        state.texts = texts;
        state.countries = countries ?? null;
        state.characters = toList(data.characters);
        state.limit = data.limit;
        state.canDelete = data.canDelete;
        state.selected = data.selected ?? null;

        showTexts();
        showCharacters();
    },
    show: () => {
        hideProblem();
        showScreen('characters');
        byId('app').classList.remove('hidden');
        showSelected();
    },
    hide: () => byId('app').classList.add('hidden')
};

window.addEventListener('message', ({ data }) => actions[data.action]?.(data));
