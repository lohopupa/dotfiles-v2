vim.pack.add({
    { src = "https://github.com/tpope/vim-dadbod.git" },
    { src = "https://github.com/kristijanhusak/vim-dadbod-ui.git" },
    { src = "https://github.com/christoomey/vim-tmux-navigator.git" },
    { src = "https://github.com/windwp/nvim-autopairs.git" },
    { src = "https://github.com/brenoprata10/nvim-highlight-colors.git" },
    { src = "https://github.com/mistweaverco/kulala.nvim.git" },
    { src = "https://github.com/vyfor/cord.nvim.git" },
})


local function get_details(opts)
    local ft = opts.filetype or ""

    local messages = {
        go = {
            "if err != nil { crying() }",
            "writing 50 lines to do what python does in 2",
            "err != nil err != nil err != nil",
            "gopher mode activated 🐹",
            "adding more goroutines to fix it",
        },
        python = {
            "using spaces like a psychopath 🤮",
            "waiting for pip to explode",
            "import this (but never read it)",
            "it works but idk why",
            "indentation error incoming...",
        },
        cs = {
            "asking microsoft for permission",
            "NullReferenceException incoming 💀",
            "AbstractFactoryBuilderManagerService.cs",
            "writing java at home",
            "visual studio loading... (day 3)",
        },
        sh = {
            "rm -rf and praying 🙏",
            "one wrong space from disaster",
            "why does this only work on MY machine",
            "sed awk grep cry",
            "#!/bin/bash and vibes",
        },
        bash = {
            "rm -rf and praying 🙏",
            "one wrong space from disaster",
            "why does this only work on MY machine",
        },
        lua = {
            "writing lua like a gigichad 😎",
            "tables all the way down",
            "1-indexed and loving it (lying)",
            "neovim plugin speedrun",
            "local M = {} my beloved",
        },
        javascript = {
            "undefined is not a function 🫠",
            "npm install node_modules (3.7GB)",
            "== vs === speedrun",
            "this is undefined. classic.",
            "adding another framework to fix it",
        },
        typescript = {
            "fighting the type checker and losing",
            "as any as any as any as any",
            "type T = T extends T ? never : T",
            "javascript but with more suffering",
            "the types are lying to me",
        },
        c = {
            "malloc and pray 🙏",
            "segmentation fault (core dumped)",
            "pointer to a pointer to a pointer",
            "memory leak speedrun",
        },
        cpp = {
            "undefined behavior and vibes",
            "template<typename suffering>",
            "segfault any% no major glitches",
            "c but angrier",
        },
        rust = {
            "fighting the borrow checker (it's winning)",
            "rewriting everything in rust",
            "cannot borrow as mutable 😭",
            "safe, fast, and miserable",
        },
        html = {
            "this isn't even a real language",
            "div in a div in a div in a div",
            "closing tags are for cowards",
            "making boxes with boxes",
        },
        css = {
            "why won't it center 😭",
            "position: absolute; and crying",
            "z-index: 99999",
            "flexbox is my religion",
        },
        java = {
            "AbstractBeanFactoryManagerBuilder.java",
            "writing c# at home",
            "enterprise mode: on ☕",
            "NullPointerException any%",
        },
        yaml = {
            "one wrong indent from production going down",
            "tabs vs spaces: the final boss",
            "kubernetes yaml #4829",
        },
        json = {
            "trailing comma moment 💀",
            "copy pasting from stackoverflow",
        },
        sql = {
            "SELECT * FROM mistakes",
            "DROP TABLE whoops",
            "LEFT JOIN my will to live",
            "N+1 queries and coping",
        },
    }

    local list = messages[ft]
    if list then
        return list[math.random(#list)]
    end

    local fallbacks = {
        "no clue what this language even is",
        "googling the syntax rn",
        "stackoverflow open in another tab",
        "committing war crimes in " .. (ft ~= "" and ft or "unknown"),
        "it compiles. don't touch it.",
    }
    return fallbacks[math.random(#fallbacks)]
end

local function get_state(opts)
    local line = opts.cursor_line or 0

    local tiers = {
        {
            max = 10,
            msgs = {
                "fresh file, fresh mistakes",
                "the suffering hasn't started yet",
                "calm before the storm",
                "line " .. line .. ". still have hope.",
                "innocent. for now.",
                "this will be 3000 lines in a week",
                "i will regret this file",
            },
        },
        {
            max = 50,
            msgs = {
                "getting into it... unfortunately",
                "too deep to quit, too early to cry",
                "line " .. line .. " and already lost",
                "the bad decisions are compiling",
                "it's not too late to delete this",
                "oh no. oh no no no.",
                "past the point of no return",
            },
        },
        {
            max = 150,
            msgs = {
                "this file is too long and so is my suffering",
                "line " .. line .. ". send help.",
                "who wrote this. oh. it was me.",
                "scrolling up takes too long now",
                "this should have been two files",
                "future me is going to hate present me",
                "i've made a terrible mistake",
            },
        },
        {
            max = 300,
            msgs = {
                "line " .. line .. ". i've lost control.",
                "this file has become sentient",
                "no one will ever refactor this",
                "i am the legacy code now",
                "god has abandoned this file",
                "the file is growing. i can't stop it.",
                "split into modules they said. i didn't.",
            },
        },
        {
            max = 500,
            msgs = {
                "line " .. line .. " is a war crime",
                "this file should be illegal",
                "i will never understand this codebase again",
                "forensic analysts will study this one day",
                "the file has achieved consciousness and it's angry",
                "longer than my will to live",
                "this is my magnum opus and my greatest shame",
            },
        },
        {
            max = 1000,
            msgs = {
                "line " .. line .. ". there is no god.",
                "i have created a monster",
                "this file has outlived three developers",
                "the scrollbar is a single pixel now",
                "estimated read time: your entire afternoon",
                "this file is load bearing. do not touch.",
                "i should be institutionalized",
            },
        },
        {
            max = math.huge,
            msgs = {
                "line " .. line .. " 💀 call the authorities",
                "this file is older than some of my coworkers",
                "civilization will end before this gets refactored",
                "the file has a lore now",
                "line " .. line .. ". i have no memory of writing most of this.",
                "archaeologists will find this in 3000 years",
                "this is beyond god. beyond man. beyond hope.",
                "i am so deeply sorry to whoever inherits this",
            },
        },
    }

    for _, tier in ipairs(tiers) do
        if line < tier.max then
            local msgs = tier.msgs
            return msgs[math.random(#msgs)]
        end
    end
end

require("nvim-autopairs").setup()

require("nvim-highlight-colors").setup()

require("kulala").setup({
    global_keymaps = false,
    global_keymaps_prefix = "<leader>r",
    kulala_keymaps_prefix = "",
})

require("cord").setup({
    idle = {
        timeout = 25000,
        details = function()
            local msgs = {
                "taking a massive dump 💩",
                "wiping front to back (learning)",
                "staring at the wall like a serial killer",
                "touching grass (medically required)",
                "contemplating which bridge to jump off",
                "went to get snacks, ate everything",
                "fell asleep on keyboard: zzzzzzzzzzzz",
                "skill issue loading...",
                "went to cry in the bathroom",
                "googling how to quit vim (day 3)",
                "arguing with my rubber duck",
                "the rubber duck won",
                "eating over the keyboard like an animal",
                "picking nose, both nostrils",
                "scrolling tiktok like a zombie 🧟",
                "doomscrolling twitter and getting dumber",
                "having an existential crisis brb",
                "lying on the floor staring at the ceiling",
                "asking chatgpt to write my code",
                "chatgpt also gave up",
                "rethinking every life choice",
                "questioning why i became a developer",
                "it's been 20 mins on one semicolon",
                "rage quit imminent",
                "stress eating again 🍕",
                "went to pee, got distracted",
                "standing in the kitchen forgetting why",
                "microwave meal #4 today",
                "outside? never heard of it",
                "social interaction? declined",
                "showering (first time this week)",
                "last shower was when? idk",
                "making coffee #7 of the day",
                "vibrating from caffeine",
                "heart palpitations from coffee ☕",
                "self medicating with energy drinks",
                "main character moment in the shower",
                "rehearsing arguments that will never happen",
                "talking to myself, losing the argument",
                "reading reddit instead of working",
                "procrastinating procrastination",
                "opening 47 new tabs and closing them all",
                "alt tabbing every 4 seconds",
                "pretending to be busy",
                "convincing myself a break is productive",
                "the break was not productive",
                "napping. not sorry.",
                "drooling on my desk",
                "dreaming about fixing that one bug",
                "the bug was in the dream too",
                "staring into the void. the void is winning.",
                "existence is a bug, not a feature",
                "contemplating the heat death of the universe",
                "nothing matters and neither does this code",
                "we are all just stack overflows waiting to happen",
                "born to suffer, forced to write unit tests",
                "the universe is 13.8 billion years old and i still can't center a div",
                "one day we all die. today feels like that day.",
                "entropy always wins",
                "everything is temporary. especially my will to live.",
                "the stars are dead. just like my motivation.",
                "floating through the void, unassigned and dereferenced",
                "null. just null.",
                "the code works. i don't know why. i'm scared.",
                "it was working yesterday. i changed nothing. it's broken.",
                "git blame says it was me. it was always me...",
                "i wrote this 3 months ago and i hate whoever did this",
                "the documentation lied",
                "there is no documentation, i am the documentation now",
                "production is on fire 🔥 went for a walk",
                "left a TODO in 2019. still there.",
                "tech debt collector knocking at the door",
                "somewhere, a server is dying because of me",
                "running on 3 hours of sleep and hatred",
                "day 4 of the same bug. i've aged 10 years.",
                "slowly becoming the legacy code i once feared",
                "i peaked in 2019 and i know it",
                "brain is 404ing",
                "mentally checking out. physically also checking out.",
                "last commit message was 'please god work'",
                "commit history is a cry for help",
                "my git log reads like a descent into madness",
                "deleted system32 in a dream last night",
                "i should have been a farmer",
                "my therapist told me to take breaks. this is too long of a break.",
                "the burnout is load bearing",
                "functioning at 12% capacity",
                "running on fumes and spite",
                "spite is the only thing keeping this app alive",
                "the computer is winning. it knows.",
                "i think the compiler hates me personally",
                "the linter is a war criminal",
                "somewhere a junior dev is touching my code right now",
                "i left a time bomb in the codebase and i don't remember where",
                "my code is in production at a hospital somewhere. sorry.",
                "wrote spaghetti code. having it for dinner.",
                "if this repo ever leaks, i go to prison",
                "deleted the wrong branch. went for a walk. didn't come back.",
                "asking claude to fix what chatgpt broke",
                "ai wrote it. i don't know what it does. shipping it.",
                "prompt engineering my way through life",
                "the ai is more confident than i am and also wrong",
                "pasting the error into chatgpt for the 6th time",
                "my entire codebase is just vibes at this point",
                "the ai is gaslighting me",
                "i am just a middleman between the ai and production",
                "the ai is a 10x developer. i am its emotional support human.",
                "rubber duck debugging but the duck has a 200B parameter model",
            }
            return msgs[math.random(#msgs)]
        end,
        state = "gone 💀",
    },
    text = {
        editing = get_details,
        viewing = get_details,
        workspace = get_state,
    },
})
