Config = {}

-- Where a player stands while they choose their character: x, y, z, heading.
-- The camera is in front of them: leave about 4 meters free there. They are alone, nobody else sees them.
Config.Place = vector4(-2152.20, -5613.62, 4.84, 186.0)

Config.Camera = {
    distance = 3.6, -- meters in front of the character
    height = 0.3,   -- meters, 0.0 is the middle of the character
    angle = -11.0,  -- a negative number looks down
    fov = 45.0,     -- a smaller number is closer
}

Config.DefaultNumberOfCharacters = 5 -- how many characters each player can have
Config.PlayersNumberOfCharacters = { -- more or fewer for some players. Their license is in the table "players" of the database
    -- { license = 'license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx', numberOfChars = 2 },
}

Config.EnableDeleteButton = true -- false: the players can't delete their characters
Config.CustomNationality = false -- true: they write what they want. false: one of the countries of data/countries.json

Config.MinAge = 18 -- the age of a new character, in years
Config.MaxAge = 99
