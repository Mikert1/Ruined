return {
  version = "1.10",
  luaversion = "5.1",
  tiledversion = "1.11.2",
  class = "",
  orientation = "orthogonal",
  renderorder = "right-down",
  width = 60,
  height = 40,
  tilewidth = 16,
  tileheight = 16,
  nextlayerid = 8,
  nextobjectid = 10,
  properties = {},
  tilesets = {
    {
      name = "world",
      firstgid = 1,
      class = "",
      tilewidth = 16,
      tileheight = 16,
      spacing = 0,
      margin = 0,
      columns = 10,
      image = "../textures/world/world.png",
      imagewidth = 160,
      imageheight = 160,
      objectalignment = "unspecified",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 16,
        height = 16
      },
      properties = {},
      wangsets = {
        {
          name = "Grass",
          class = "",
          tile = 20,
          wangsettype = "corner",
          properties = {},
          colors = {
            {
              color = { 90, 176, 51 },
              name = "Grass",
              class = "",
              probability = 1,
              tile = 0,
              properties = {}
            },
            {
              color = { 28, 110, 42 },
              name = "Tall grass",
              class = "",
              probability = 1,
              tile = 20,
              properties = {}
            },
            {
              color = { 154, 107, 31 },
              name = "Dirt path",
              class = "",
              probability = 1,
              tile = 71,
              properties = {}
            }
          },
          wangtiles = {
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 0
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 6
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 7
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 8
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 9
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 16
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 17
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 18
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 19
            },
            {
              wangid = { 0, 2, 0, 2, 0, 2, 0, 2 },
              tileid = 20
            },
            {
              wangid = { 0, 1, 0, 1, 0, 2, 0, 2 },
              tileid = 21
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 26
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 27
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 28
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 29
            },
            {
              wangid = { 0, 2, 0, 1, 0, 1, 0, 2 },
              tileid = 30
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 2 },
              tileid = 31
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 36
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 1 },
              tileid = 37
            },
            {
              wangid = { 0, 3, 0, 3, 0, 3, 0, 3 },
              tileid = 38
            },
            {
              wangid = { 0, 3, 0, 3, 0, 3, 0, 3 },
              tileid = 39
            },
            {
              wangid = { 0, 2, 0, 1, 0, 2, 0, 2 },
              tileid = 40
            },
            {
              wangid = { 0, 2, 0, 2, 0, 2, 0, 2 },
              tileid = 41
            },
            {
              wangid = { 0, 2, 0, 2, 0, 2, 0, 2 },
              tileid = 44
            },
            {
              wangid = { 0, 1, 0, 2, 0, 1, 0, 2 },
              tileid = 45
            },
            {
              wangid = { 0, 2, 0, 1, 0, 2, 0, 1 },
              tileid = 46
            },
            {
              wangid = { 0, 1, 0, 2, 0, 2, 0, 1 },
              tileid = 52
            },
            {
              wangid = { 0, 2, 0, 2, 0, 1, 0, 1 },
              tileid = 53
            },
            {
              wangid = { 0, 1, 0, 2, 0, 1, 0, 1 },
              tileid = 54
            },
            {
              wangid = { 0, 1, 0, 1, 0, 2, 0, 1 },
              tileid = 55
            },
            {
              wangid = { 0, 2, 0, 1, 0, 1, 0, 1 },
              tileid = 56
            },
            {
              wangid = { 0, 2, 0, 2, 0, 1, 0, 2 },
              tileid = 57
            },
            {
              wangid = { 0, 2, 0, 2, 0, 2, 0, 1 },
              tileid = 58
            },
            {
              wangid = { 0, 1, 0, 2, 0, 2, 0, 2 },
              tileid = 59
            },
            {
              wangid = { 0, 1, 0, 3, 0, 1, 0, 1 },
              tileid = 60
            },
            {
              wangid = { 0, 1, 0, 3, 0, 3, 0, 1 },
              tileid = 61
            },
            {
              wangid = { 0, 1, 0, 1, 0, 3, 0, 1 },
              tileid = 62
            },
            {
              wangid = { 0, 3, 0, 1, 0, 3, 0, 3 },
              tileid = 67
            },
            {
              wangid = { 0, 3, 0, 3, 0, 1, 0, 3 },
              tileid = 68
            },
            {
              wangid = { 0, 1, 0, 3, 0, 3, 0, 3 },
              tileid = 69
            },
            {
              wangid = { 0, 3, 0, 3, 0, 1, 0, 1 },
              tileid = 70
            },
            {
              wangid = { 0, 3, 0, 3, 0, 3, 0, 3 },
              tileid = 71
            },
            {
              wangid = { 0, 1, 0, 1, 0, 3, 0, 3 },
              tileid = 72
            },
            {
              wangid = { 0, 3, 0, 1, 0, 1, 0, 1 },
              tileid = 80
            },
            {
              wangid = { 0, 3, 0, 1, 0, 1, 0, 3 },
              tileid = 81
            },
            {
              wangid = { 0, 1, 0, 1, 0, 1, 0, 3 },
              tileid = 82
            },
            {
              wangid = { 0, 3, 0, 3, 0, 3, 0, 1 },
              tileid = 90
            },
            {
              wangid = { 0, 1, 0, 3, 0, 1, 0, 3 },
              tileid = 91
            },
            {
              wangid = { 0, 3, 0, 1, 0, 3, 0, 1 },
              tileid = 92
            }
          }
        }
      },
      tilecount = 100,
      tiles = {
        {
          id = 6,
          probability = 0.7
        },
        {
          id = 7,
          probability = 0.7
        },
        {
          id = 8,
          probability = 0.7
        },
        {
          id = 9,
          probability = 0.7
        },
        {
          id = 10,
          animation = {
            {
              tileid = 10,
              duration = 600
            },
            {
              tileid = 11,
              duration = 500
            }
          }
        },
        {
          id = 12,
          animation = {
            {
              tileid = 12,
              duration = 600
            },
            {
              tileid = 51,
              duration = 500
            }
          }
        },
        {
          id = 16,
          probability = 0.7
        },
        {
          id = 17,
          probability = 0.04
        },
        {
          id = 18,
          probability = 0.04
        },
        {
          id = 19,
          probability = 0.04
        },
        {
          id = 26,
          probability = 0.04
        },
        {
          id = 27,
          probability = 0.04
        },
        {
          id = 28,
          probability = 0.03
        },
        {
          id = 29,
          probability = 0.03
        },
        {
          id = 36,
          probability = 0.03
        },
        {
          id = 37,
          probability = 0.03
        },
        {
          id = 38,
          probability = 0.1
        },
        {
          id = 39,
          probability = 0.1
        },
        {
          id = 41,
          probability = 0.6
        },
        {
          id = 44,
          probability = 0.6
        },
        {
          id = 50,
          animation = {
            {
              tileid = 50,
              duration = 600
            },
            {
              tileid = 43,
              duration = 500
            }
          }
        }
      }
    },
    {
      name = "trees",
      firstgid = 101,
      class = "",
      tilewidth = 48,
      tileheight = 64,
      spacing = 0,
      margin = 0,
      columns = 2,
      image = "../textures/world/trees.png",
      imagewidth = 96,
      imageheight = 64,
      objectalignment = "unspecified",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 48,
        height = 64
      },
      properties = {},
      wangsets = {},
      tilecount = 2,
      tiles = {
        {
          id = 0,
          objectGroup = {
            type = "objectgroup",
            draworder = "index",
            id = 2,
            name = "",
            class = "",
            visible = true,
            opacity = 1,
            offsetx = 0,
            offsety = 0,
            parallaxx = 1,
            parallaxy = 1,
            properties = {},
            objects = {
              {
                id = 1,
                name = "trunk",
                type = "",
                shape = "rectangle",
                x = 17,
                y = 54,
                width = 14,
                height = 4,
                rotation = 0,
                visible = true,
                properties = {
                  ["collidable"] = true
                }
              }
            }
          }
        },
        {
          id = 1,
          objectGroup = {
            type = "objectgroup",
            draworder = "index",
            id = 2,
            name = "",
            class = "",
            visible = true,
            opacity = 1,
            offsetx = 0,
            offsety = 0,
            parallaxx = 1,
            parallaxy = 1,
            properties = {},
            objects = {
              {
                id = 1,
                name = "trunk",
                type = "",
                shape = "rectangle",
                x = 17,
                y = 54,
                width = 14,
                height = 4,
                rotation = 0,
                visible = true,
                properties = {
                  ["collidable"] = true
                }
              }
            }
          }
        }
      }
    },
    {
      name = "water",
      firstgid = 103,
      class = "",
      tilewidth = 16,
      tileheight = 16,
      spacing = 0,
      margin = 0,
      columns = 24,
      image = "../textures/world/water.png",
      imagewidth = 384,
      imageheight = 224,
      objectalignment = "unspecified",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 16,
        height = 16
      },
      properties = {},
      wangsets = {},
      tilecount = 336,
      tiles = {
        {
          id = 0,
          animation = {
            {
              tileid = 0,
              duration = 125
            },
            {
              tileid = 1,
              duration = 125
            },
            {
              tileid = 2,
              duration = 125
            },
            {
              tileid = 3,
              duration = 125
            },
            {
              tileid = 4,
              duration = 125
            },
            {
              tileid = 5,
              duration = 125
            },
            {
              tileid = 6,
              duration = 125
            },
            {
              tileid = 7,
              duration = 125
            },
            {
              tileid = 8,
              duration = 125
            },
            {
              tileid = 9,
              duration = 125
            },
            {
              tileid = 10,
              duration = 125
            },
            {
              tileid = 11,
              duration = 125
            },
            {
              tileid = 12,
              duration = 125
            },
            {
              tileid = 13,
              duration = 125
            },
            {
              tileid = 14,
              duration = 125
            },
            {
              tileid = 15,
              duration = 125
            },
            {
              tileid = 16,
              duration = 125
            },
            {
              tileid = 17,
              duration = 125
            },
            {
              tileid = 18,
              duration = 125
            },
            {
              tileid = 19,
              duration = 125
            },
            {
              tileid = 20,
              duration = 125
            },
            {
              tileid = 21,
              duration = 125
            },
            {
              tileid = 22,
              duration = 125
            },
            {
              tileid = 23,
              duration = 125
            }
          }
        },
        {
          id = 24,
          animation = {
            {
              tileid = 24,
              duration = 125
            },
            {
              tileid = 25,
              duration = 125
            },
            {
              tileid = 26,
              duration = 125
            },
            {
              tileid = 27,
              duration = 125
            },
            {
              tileid = 28,
              duration = 125
            },
            {
              tileid = 29,
              duration = 125
            },
            {
              tileid = 30,
              duration = 125
            },
            {
              tileid = 31,
              duration = 125
            },
            {
              tileid = 32,
              duration = 125
            },
            {
              tileid = 33,
              duration = 125
            },
            {
              tileid = 34,
              duration = 125
            },
            {
              tileid = 35,
              duration = 125
            },
            {
              tileid = 36,
              duration = 125
            },
            {
              tileid = 37,
              duration = 125
            },
            {
              tileid = 38,
              duration = 125
            },
            {
              tileid = 39,
              duration = 125
            },
            {
              tileid = 40,
              duration = 125
            },
            {
              tileid = 41,
              duration = 125
            },
            {
              tileid = 42,
              duration = 125
            },
            {
              tileid = 43,
              duration = 125
            },
            {
              tileid = 44,
              duration = 125
            },
            {
              tileid = 45,
              duration = 125
            },
            {
              tileid = 46,
              duration = 125
            },
            {
              tileid = 47,
              duration = 125
            }
          }
        },
        {
          id = 48,
          animation = {
            {
              tileid = 48,
              duration = 125
            },
            {
              tileid = 49,
              duration = 125
            },
            {
              tileid = 50,
              duration = 125
            },
            {
              tileid = 51,
              duration = 125
            },
            {
              tileid = 52,
              duration = 125
            },
            {
              tileid = 53,
              duration = 125
            },
            {
              tileid = 54,
              duration = 125
            },
            {
              tileid = 55,
              duration = 125
            },
            {
              tileid = 56,
              duration = 125
            },
            {
              tileid = 57,
              duration = 125
            },
            {
              tileid = 58,
              duration = 125
            },
            {
              tileid = 59,
              duration = 125
            },
            {
              tileid = 60,
              duration = 125
            },
            {
              tileid = 61,
              duration = 125
            },
            {
              tileid = 62,
              duration = 125
            },
            {
              tileid = 63,
              duration = 125
            },
            {
              tileid = 64,
              duration = 125
            },
            {
              tileid = 65,
              duration = 125
            },
            {
              tileid = 66,
              duration = 125
            },
            {
              tileid = 67,
              duration = 125
            },
            {
              tileid = 68,
              duration = 125
            },
            {
              tileid = 69,
              duration = 125
            },
            {
              tileid = 70,
              duration = 125
            },
            {
              tileid = 71,
              duration = 125
            }
          }
        },
        {
          id = 72,
          animation = {
            {
              tileid = 72,
              duration = 125
            },
            {
              tileid = 73,
              duration = 125
            },
            {
              tileid = 74,
              duration = 125
            },
            {
              tileid = 75,
              duration = 125
            },
            {
              tileid = 76,
              duration = 125
            },
            {
              tileid = 77,
              duration = 125
            },
            {
              tileid = 78,
              duration = 125
            },
            {
              tileid = 79,
              duration = 125
            },
            {
              tileid = 80,
              duration = 125
            },
            {
              tileid = 81,
              duration = 125
            },
            {
              tileid = 82,
              duration = 125
            },
            {
              tileid = 83,
              duration = 125
            },
            {
              tileid = 84,
              duration = 125
            },
            {
              tileid = 85,
              duration = 125
            },
            {
              tileid = 86,
              duration = 125
            },
            {
              tileid = 87,
              duration = 125
            },
            {
              tileid = 88,
              duration = 125
            },
            {
              tileid = 89,
              duration = 125
            },
            {
              tileid = 90,
              duration = 125
            },
            {
              tileid = 91,
              duration = 125
            },
            {
              tileid = 92,
              duration = 125
            },
            {
              tileid = 93,
              duration = 125
            },
            {
              tileid = 94,
              duration = 125
            },
            {
              tileid = 95,
              duration = 125
            }
          }
        },
        {
          id = 96,
          animation = {
            {
              tileid = 96,
              duration = 125
            },
            {
              tileid = 97,
              duration = 125
            },
            {
              tileid = 98,
              duration = 125
            },
            {
              tileid = 99,
              duration = 125
            },
            {
              tileid = 100,
              duration = 125
            },
            {
              tileid = 101,
              duration = 125
            },
            {
              tileid = 102,
              duration = 125
            },
            {
              tileid = 103,
              duration = 125
            },
            {
              tileid = 104,
              duration = 125
            },
            {
              tileid = 105,
              duration = 125
            },
            {
              tileid = 106,
              duration = 125
            },
            {
              tileid = 107,
              duration = 125
            },
            {
              tileid = 108,
              duration = 125
            },
            {
              tileid = 109,
              duration = 125
            },
            {
              tileid = 110,
              duration = 125
            },
            {
              tileid = 111,
              duration = 125
            },
            {
              tileid = 112,
              duration = 125
            },
            {
              tileid = 113,
              duration = 125
            },
            {
              tileid = 114,
              duration = 125
            },
            {
              tileid = 115,
              duration = 125
            },
            {
              tileid = 116,
              duration = 125
            },
            {
              tileid = 117,
              duration = 125
            },
            {
              tileid = 118,
              duration = 125
            },
            {
              tileid = 119,
              duration = 125
            }
          }
        },
        {
          id = 120,
          animation = {
            {
              tileid = 120,
              duration = 125
            },
            {
              tileid = 121,
              duration = 125
            },
            {
              tileid = 122,
              duration = 125
            },
            {
              tileid = 123,
              duration = 125
            },
            {
              tileid = 124,
              duration = 125
            },
            {
              tileid = 125,
              duration = 125
            },
            {
              tileid = 126,
              duration = 125
            },
            {
              tileid = 127,
              duration = 125
            },
            {
              tileid = 128,
              duration = 125
            },
            {
              tileid = 129,
              duration = 125
            },
            {
              tileid = 130,
              duration = 125
            },
            {
              tileid = 131,
              duration = 125
            },
            {
              tileid = 132,
              duration = 125
            },
            {
              tileid = 133,
              duration = 125
            },
            {
              tileid = 134,
              duration = 125
            },
            {
              tileid = 135,
              duration = 125
            },
            {
              tileid = 136,
              duration = 125
            },
            {
              tileid = 137,
              duration = 125
            },
            {
              tileid = 138,
              duration = 125
            },
            {
              tileid = 139,
              duration = 125
            },
            {
              tileid = 140,
              duration = 125
            },
            {
              tileid = 141,
              duration = 125
            },
            {
              tileid = 142,
              duration = 125
            },
            {
              tileid = 143,
              duration = 125
            }
          }
        },
        {
          id = 144,
          animation = {
            {
              tileid = 144,
              duration = 125
            },
            {
              tileid = 145,
              duration = 125
            },
            {
              tileid = 146,
              duration = 125
            },
            {
              tileid = 147,
              duration = 125
            },
            {
              tileid = 148,
              duration = 125
            },
            {
              tileid = 149,
              duration = 125
            },
            {
              tileid = 150,
              duration = 125
            },
            {
              tileid = 151,
              duration = 125
            },
            {
              tileid = 152,
              duration = 125
            },
            {
              tileid = 153,
              duration = 125
            },
            {
              tileid = 154,
              duration = 125
            },
            {
              tileid = 155,
              duration = 125
            },
            {
              tileid = 156,
              duration = 125
            },
            {
              tileid = 157,
              duration = 125
            },
            {
              tileid = 158,
              duration = 125
            },
            {
              tileid = 159,
              duration = 125
            },
            {
              tileid = 160,
              duration = 125
            },
            {
              tileid = 161,
              duration = 125
            },
            {
              tileid = 162,
              duration = 125
            },
            {
              tileid = 163,
              duration = 125
            },
            {
              tileid = 164,
              duration = 125
            },
            {
              tileid = 165,
              duration = 125
            },
            {
              tileid = 166,
              duration = 125
            },
            {
              tileid = 167,
              duration = 125
            }
          }
        },
        {
          id = 168,
          animation = {
            {
              tileid = 168,
              duration = 125
            },
            {
              tileid = 169,
              duration = 125
            },
            {
              tileid = 170,
              duration = 125
            },
            {
              tileid = 171,
              duration = 125
            },
            {
              tileid = 172,
              duration = 125
            },
            {
              tileid = 173,
              duration = 125
            },
            {
              tileid = 174,
              duration = 125
            },
            {
              tileid = 175,
              duration = 125
            },
            {
              tileid = 176,
              duration = 125
            },
            {
              tileid = 177,
              duration = 125
            },
            {
              tileid = 178,
              duration = 125
            },
            {
              tileid = 179,
              duration = 125
            },
            {
              tileid = 180,
              duration = 125
            },
            {
              tileid = 181,
              duration = 125
            },
            {
              tileid = 182,
              duration = 125
            },
            {
              tileid = 183,
              duration = 125
            },
            {
              tileid = 184,
              duration = 125
            },
            {
              tileid = 185,
              duration = 125
            },
            {
              tileid = 186,
              duration = 125
            },
            {
              tileid = 187,
              duration = 125
            },
            {
              tileid = 188,
              duration = 125
            },
            {
              tileid = 189,
              duration = 125
            },
            {
              tileid = 190,
              duration = 125
            },
            {
              tileid = 191,
              duration = 125
            }
          }
        },
        {
          id = 192,
          animation = {
            {
              tileid = 192,
              duration = 125
            },
            {
              tileid = 193,
              duration = 125
            },
            {
              tileid = 194,
              duration = 125
            },
            {
              tileid = 195,
              duration = 125
            },
            {
              tileid = 196,
              duration = 125
            },
            {
              tileid = 197,
              duration = 125
            },
            {
              tileid = 198,
              duration = 125
            },
            {
              tileid = 199,
              duration = 125
            },
            {
              tileid = 200,
              duration = 125
            },
            {
              tileid = 201,
              duration = 125
            },
            {
              tileid = 202,
              duration = 125
            },
            {
              tileid = 203,
              duration = 125
            },
            {
              tileid = 204,
              duration = 125
            },
            {
              tileid = 205,
              duration = 125
            },
            {
              tileid = 206,
              duration = 125
            },
            {
              tileid = 207,
              duration = 125
            },
            {
              tileid = 208,
              duration = 125
            },
            {
              tileid = 209,
              duration = 125
            },
            {
              tileid = 210,
              duration = 125
            },
            {
              tileid = 211,
              duration = 125
            },
            {
              tileid = 212,
              duration = 125
            },
            {
              tileid = 213,
              duration = 125
            },
            {
              tileid = 214,
              duration = 125
            },
            {
              tileid = 215,
              duration = 125
            }
          }
        },
        {
          id = 216,
          animation = {
            {
              tileid = 216,
              duration = 125
            },
            {
              tileid = 217,
              duration = 125
            },
            {
              tileid = 218,
              duration = 125
            },
            {
              tileid = 219,
              duration = 125
            },
            {
              tileid = 220,
              duration = 125
            },
            {
              tileid = 221,
              duration = 125
            },
            {
              tileid = 222,
              duration = 125
            },
            {
              tileid = 223,
              duration = 125
            },
            {
              tileid = 224,
              duration = 125
            },
            {
              tileid = 225,
              duration = 125
            },
            {
              tileid = 226,
              duration = 125
            },
            {
              tileid = 227,
              duration = 125
            },
            {
              tileid = 228,
              duration = 125
            },
            {
              tileid = 229,
              duration = 125
            },
            {
              tileid = 230,
              duration = 125
            },
            {
              tileid = 231,
              duration = 125
            },
            {
              tileid = 232,
              duration = 125
            },
            {
              tileid = 233,
              duration = 125
            },
            {
              tileid = 234,
              duration = 125
            },
            {
              tileid = 235,
              duration = 125
            },
            {
              tileid = 236,
              duration = 125
            },
            {
              tileid = 237,
              duration = 125
            },
            {
              tileid = 238,
              duration = 125
            },
            {
              tileid = 239,
              duration = 125
            }
          }
        },
        {
          id = 240,
          animation = {
            {
              tileid = 240,
              duration = 125
            },
            {
              tileid = 241,
              duration = 125
            },
            {
              tileid = 242,
              duration = 125
            },
            {
              tileid = 243,
              duration = 125
            },
            {
              tileid = 244,
              duration = 125
            },
            {
              tileid = 245,
              duration = 125
            },
            {
              tileid = 246,
              duration = 125
            },
            {
              tileid = 247,
              duration = 125
            },
            {
              tileid = 248,
              duration = 125
            },
            {
              tileid = 249,
              duration = 125
            },
            {
              tileid = 250,
              duration = 125
            },
            {
              tileid = 251,
              duration = 125
            },
            {
              tileid = 252,
              duration = 125
            },
            {
              tileid = 253,
              duration = 125
            },
            {
              tileid = 254,
              duration = 125
            },
            {
              tileid = 255,
              duration = 125
            },
            {
              tileid = 256,
              duration = 125
            },
            {
              tileid = 257,
              duration = 125
            },
            {
              tileid = 258,
              duration = 125
            },
            {
              tileid = 259,
              duration = 125
            },
            {
              tileid = 260,
              duration = 125
            },
            {
              tileid = 261,
              duration = 125
            },
            {
              tileid = 262,
              duration = 125
            },
            {
              tileid = 263,
              duration = 125
            }
          }
        },
        {
          id = 264,
          animation = {
            {
              tileid = 264,
              duration = 125
            },
            {
              tileid = 265,
              duration = 125
            },
            {
              tileid = 266,
              duration = 125
            },
            {
              tileid = 267,
              duration = 125
            },
            {
              tileid = 268,
              duration = 125
            },
            {
              tileid = 269,
              duration = 125
            },
            {
              tileid = 270,
              duration = 125
            },
            {
              tileid = 271,
              duration = 125
            },
            {
              tileid = 272,
              duration = 125
            },
            {
              tileid = 273,
              duration = 125
            },
            {
              tileid = 274,
              duration = 125
            },
            {
              tileid = 275,
              duration = 125
            },
            {
              tileid = 276,
              duration = 125
            },
            {
              tileid = 277,
              duration = 125
            },
            {
              tileid = 278,
              duration = 125
            },
            {
              tileid = 279,
              duration = 125
            },
            {
              tileid = 280,
              duration = 125
            },
            {
              tileid = 281,
              duration = 125
            },
            {
              tileid = 282,
              duration = 125
            },
            {
              tileid = 283,
              duration = 125
            },
            {
              tileid = 284,
              duration = 125
            },
            {
              tileid = 285,
              duration = 125
            },
            {
              tileid = 286,
              duration = 125
            },
            {
              tileid = 287,
              duration = 125
            }
          }
        },
        {
          id = 288,
          animation = {
            {
              tileid = 288,
              duration = 125
            },
            {
              tileid = 289,
              duration = 125
            },
            {
              tileid = 290,
              duration = 125
            },
            {
              tileid = 291,
              duration = 125
            },
            {
              tileid = 292,
              duration = 125
            },
            {
              tileid = 293,
              duration = 125
            },
            {
              tileid = 294,
              duration = 125
            },
            {
              tileid = 295,
              duration = 125
            },
            {
              tileid = 296,
              duration = 125
            },
            {
              tileid = 297,
              duration = 125
            },
            {
              tileid = 298,
              duration = 125
            },
            {
              tileid = 299,
              duration = 125
            },
            {
              tileid = 300,
              duration = 125
            },
            {
              tileid = 301,
              duration = 125
            },
            {
              tileid = 302,
              duration = 125
            },
            {
              tileid = 303,
              duration = 125
            },
            {
              tileid = 304,
              duration = 125
            },
            {
              tileid = 305,
              duration = 125
            },
            {
              tileid = 306,
              duration = 125
            },
            {
              tileid = 307,
              duration = 125
            },
            {
              tileid = 308,
              duration = 125
            },
            {
              tileid = 309,
              duration = 125
            },
            {
              tileid = 310,
              duration = 125
            },
            {
              tileid = 311,
              duration = 125
            }
          }
        },
        {
          id = 312,
          animation = {
            {
              tileid = 312,
              duration = 125
            },
            {
              tileid = 313,
              duration = 125
            },
            {
              tileid = 314,
              duration = 125
            },
            {
              tileid = 315,
              duration = 125
            },
            {
              tileid = 316,
              duration = 125
            },
            {
              tileid = 317,
              duration = 125
            },
            {
              tileid = 318,
              duration = 125
            },
            {
              tileid = 319,
              duration = 125
            },
            {
              tileid = 320,
              duration = 125
            },
            {
              tileid = 321,
              duration = 125
            },
            {
              tileid = 322,
              duration = 125
            },
            {
              tileid = 323,
              duration = 125
            },
            {
              tileid = 324,
              duration = 125
            },
            {
              tileid = 325,
              duration = 125
            },
            {
              tileid = 326,
              duration = 125
            },
            {
              tileid = 327,
              duration = 125
            },
            {
              tileid = 328,
              duration = 125
            },
            {
              tileid = 329,
              duration = 125
            },
            {
              tileid = 330,
              duration = 125
            },
            {
              tileid = 331,
              duration = 125
            },
            {
              tileid = 332,
              duration = 125
            },
            {
              tileid = 333,
              duration = 125
            },
            {
              tileid = 334,
              duration = 125
            },
            {
              tileid = 335,
              duration = 125
            }
          }
        }
      }
    },
    {
      name = "lake",
      firstgid = 439,
      class = "",
      tilewidth = 16,
      tileheight = 16,
      spacing = 0,
      margin = 0,
      columns = 6,
      image = "../textures/world/lake.png",
      imagewidth = 96,
      imageheight = 80,
      objectalignment = "unspecified",
      tilerendersize = "tile",
      fillmode = "stretch",
      tileoffset = {
        x = 0,
        y = 0
      },
      grid = {
        orientation = "orthogonal",
        width = 16,
        height = 16
      },
      properties = {},
      wangsets = {},
      tilecount = 30,
      tiles = {
        {
          id = 1,
          probability = 0.67
        },
        {
          id = 2,
          probability = 0.67
        },
        {
          id = 3,
          probability = 0.67
        },
        {
          id = 4,
          probability = 0.67
        },
        {
          id = 5,
          probability = 0.67
        },
        {
          id = 14,
          probability = 0.33
        },
        {
          id = 16,
          probability = 0.33
        },
        {
          id = 17,
          probability = 0.33
        },
        {
          id = 21,
          probability = 0.33
        },
        {
          id = 22,
          probability = 0.33
        },
        {
          id = 23,
          probability = 0.33
        },
        {
          id = 27,
          probability = 0.33
        },
        {
          id = 29,
          probability = 0.33
        }
      }
    }
  },
  layers = {
    {
      type = "tilelayer",
      x = 0,
      y = 0,
      width = 60,
      height = 40,
      id = 3,
      name = "ground",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      encoding = "lua",
      data = {
        42, 45, 21, 45, 21, 42, 21, 21, 45, 42, 21, 45, 45, 21, 42, 42, 45, 45, 21, 45, 42, 42, 45, 21, 21, 21, 21, 21, 21, 21, 10, 7, 8, 1, 7, 7, 37, 7, 10, 1, 9, 17, 1, 10, 8, 17, 8, 10, 7, 9, 10, 30, 7, 1, 10, 8, 9, 10, 7, 10,
        42, 42, 45, 45, 21, 45, 21, 45, 45, 21, 45, 42, 21, 45, 45, 21, 21, 42, 45, 21, 42, 45, 45, 21, 42, 45, 21, 21, 42, 45, 10, 1, 1, 1, 1, 17, 10, 9, 8, 8, 10, 8, 17, 1, 7, 1, 1, 1, 8, 1, 9, 1, 8, 17, 9, 9, 10, 17, 1, 17,
        21, 21, 45, 45, 41, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 31, 9, 10, 8, 8, 9, 10, 7, 9, 1, 8, 10, 9, 17, 1, 8, 1, 7, 7, 9, 1, 7, 7, 10, 10, 7, 17, 9, 10, 8, 7,
        42, 41, 31, 31, 32, 1, 1, 7, 8, 1, 28, 17, 7, 10, 8, 17, 1, 1, 7, 1, 8, 8, 8, 7, 10, 9, 9, 9, 10, 9, 7, 10, 10, 37, 9, 10, 17, 10, 1, 9, 1, 1, 8, 7, 7, 9, 9, 17, 9, 7, 17, 10, 7, 8, 1, 1, 10, 1, 17, 9,
        45, 22, 9, 9, 9, 9, 10, 17, 1, 10, 7, 19, 1, 10, 17, 8, 29, 1, 8, 17, 17, 1, 10, 10, 1, 8, 17, 8, 1, 10, 9, 1, 10, 9, 7, 10, 8, 10, 7, 10, 7, 7, 17, 8, 1, 7, 1, 17, 1, 10, 17, 1, 1, 10, 9, 8, 7, 10, 7, 8,
        45, 22, 1, 1, 8, 61, 62, 62, 62, 62, 62, 62, 62, 62, 62, 62, 62, 62, 63, 7, 10, 7, 9, 18, 7, 7, 20, 8, 1, 8, 9, 17, 17, 9, 1, 10, 1, 8, 10, 17, 7, 9, 9, 8, 10, 8, 17, 1, 1, 8, 1, 8, 10, 1, 17, 9, 1, 10, 7, 17,
        31, 32, 7, 7, 8, 71, 72, 72, 72, 39, 72, 72, 72, 72, 72, 72, 72, 39, 73, 8, 1, 10, 10, 8, 17, 7, 1, 9, 7, 17, 17, 1, 1, 10, 1, 9, 9, 1, 1, 7, 17, 1, 9, 10, 17, 7, 1, 7, 1, 10, 7, 1, 9, 9, 7, 1, 9, 1, 17, 17,
        17, 7, 17, 7, 7, 81, 82, 82, 82, 82, 82, 82, 82, 82, 82, 82, 82, 82, 83, 17, 1, 1, 10, 1, 10, 19, 10, 1, 27, 8, 10, 9, 1, 1, 7, 17, 1, 8, 17, 37, 7, 1, 7, 17, 7, 8, 1, 1, 1, 1, 38, 7, 10, 10, 17, 9, 9, 8, 17, 17,
        1, 30, 10, 10, 10, 17, 8, 7, 1, 8, 1, 10, 10, 29, 7, 17, 9, 1, 29, 38, 9, 7, 1, 17, 28, 7, 7, 9, 1, 37, 19, 1, 1, 7, 10, 29, 1, 7, 10, 8, 1, 10, 17, 7, 10, 8, 8, 7, 8, 7, 17, 7, 9, 9, 17, 17, 10, 17, 9, 8,
        439, 443, 441, 442, 439, 443, 442, 441, 442, 439, 440, 441, 442, 439, 443, 439, 441, 439, 444, 442, 444, 441, 439, 441, 442, 439, 444, 440, 439, 444, 17, 9, 10, 10, 8, 9, 1, 7, 1, 10, 7, 1, 1, 1, 8, 8, 10, 1, 7, 8, 7, 17, 7, 7, 10, 17, 9, 1, 9, 10,
        445, 450, 447, 448, 446, 448, 445, 446, 450, 446, 449, 446, 450, 449, 448, 449, 447, 449, 445, 448, 450, 446, 450, 449, 447, 446, 448, 446, 450, 446, 17, 8, 17, 9, 9, 10, 1, 17, 8, 10, 10, 7, 17, 7, 7, 1, 10, 17, 8, 1, 7, 30, 1, 17, 8, 7, 7, 9, 10, 1,
        451, 452, 454, 456, 452, 454, 452, 454, 451, 454, 452, 454, 451, 452, 453, 456, 452, 454, 451, 452, 451, 455, 454, 452, 454, 453, 455, 456, 452, 456, 10, 17, 8, 1, 9, 9, 17, 17, 7, 17, 17, 17, 17, 8, 10, 7, 1, 1, 9, 10, 29, 10, 17, 17, 7, 9, 1, 17, 9, 1,
        456, 453, 455, 452, 453, 451, 455, 451, 452, 455, 454, 452, 455, 451, 452, 451, 453, 451, 452, 453, 455, 456, 454, 452, 451, 456, 452, 454, 451, 452, 7, 20, 7, 7, 8, 1, 9, 9, 10, 9, 8, 10, 10, 1, 17, 1, 17, 7, 7, 17, 17, 9, 7, 9, 7, 1, 1, 1, 1, 8,
        461, 459, 461, 459, 458, 459, 461, 458, 459, 457, 460, 457, 460, 462, 457, 459, 458, 461, 459, 457, 459, 462, 460, 457, 458, 457, 458, 459, 457, 461, 9, 9, 27, 10, 1, 1, 1, 8, 9, 10, 1, 9, 9, 9, 1, 1, 10, 29, 17, 17, 17, 7, 38, 9, 1, 1, 10, 8, 7, 10,
        466, 463, 465, 464, 465, 463, 464, 463, 465, 467, 465, 463, 467, 466, 467, 465, 463, 465, 463, 467, 463, 467, 463, 467, 464, 463, 465, 464, 467, 464, 9, 10, 7, 10, 1, 10, 9, 17, 1, 10, 1, 1, 10, 1, 7, 10, 1, 9, 38, 8, 17, 9, 17, 17, 1, 7, 10, 10, 17, 8,
        465, 466, 468, 463, 466, 465, 467, 468, 464, 467, 464, 466, 463, 467, 468, 464, 465, 468, 463, 464, 463, 467, 465, 464, 466, 463, 467, 464, 465, 464, 1, 17, 10, 10, 9, 7, 10, 7, 9, 8, 17, 10, 8, 1, 1, 7, 8, 17, 1, 17, 10, 17, 1, 8, 1, 10, 8, 8, 7, 7,
        464, 463, 464, 465, 463, 467, 465, 467, 464, 463, 465, 464, 466, 468, 463, 465, 464, 467, 466, 467, 465, 467, 465, 467, 465, 467, 463, 468, 464, 466, 8, 17, 17, 17, 8, 17, 7, 9, 9, 10, 7, 10, 10, 17, 17, 10, 7, 8, 10, 7, 1, 8, 29, 7, 7, 9, 9, 17, 9, 9,
        467, 468, 467, 463, 465, 464, 465, 463, 466, 463, 465, 468, 466, 465, 463, 468, 466, 463, 465, 467, 465, 463, 468, 464, 463, 467, 463, 467, 463, 466, 9, 7, 17, 8, 10, 1, 7, 8, 17, 10, 17, 8, 10, 1, 9, 9, 9, 1, 1, 7, 10, 8, 10, 10, 9, 1, 1, 9, 1, 1,
        464, 465, 468, 465, 464, 466, 464, 463, 465, 463, 464, 468, 463, 467, 468, 466, 463, 465, 463, 466, 467, 463, 464, 465, 463, 465, 464, 467, 464, 463, 8, 7, 7, 9, 10, 8, 10, 7, 17, 1, 8, 9, 7, 10, 1, 1, 9, 8, 17, 7, 10, 9, 7, 10, 10, 8, 17, 1, 9, 17,
        9, 1, 1, 10, 17, 17, 17, 9, 7, 8, 17, 7, 17, 1, 17, 7, 8, 7, 8, 8, 7, 17, 9, 8, 17, 10, 8, 1, 9, 1, 7, 10, 8, 8, 17, 9, 10, 9, 1, 1, 9, 9, 10, 7, 1, 10, 1, 7, 10, 10, 1, 7, 7, 17, 10, 7, 17, 1, 1, 17,
        8, 10, 1, 9, 9, 8, 9, 10, 9, 1, 1, 7, 10, 7, 1, 9, 7, 1, 7, 7, 10, 1, 17, 7, 8, 7, 10, 17, 8, 10, 1, 10, 10, 10, 8, 9, 9, 7, 8, 1, 7, 17, 10, 10, 9, 10, 1, 1, 20, 7, 10, 1, 1, 10, 10, 17, 1, 7, 17, 8,
        17, 17, 10, 7, 10, 10, 30, 1, 9, 10, 9, 9, 9, 7, 10, 8, 9, 1, 17, 17, 8, 17, 17, 17, 1, 1, 8, 9, 9, 7, 7, 7, 10, 10, 9, 37, 8, 10, 10, 7, 1, 10, 1, 8, 9, 10, 7, 17, 9, 10, 8, 9, 1, 9, 8, 10, 9, 9, 1, 1,
        9, 10, 10, 10, 1, 7, 1, 8, 1, 7, 17, 17, 10, 17, 1, 1, 9, 1, 8, 7, 10, 17, 9, 10, 9, 7, 17, 7, 17, 1, 7, 9, 7, 17, 7, 1, 10, 7, 7, 8, 1, 10, 9, 1, 8, 10, 10, 9, 18, 1, 9, 7, 17, 10, 8, 1, 17, 17, 8, 9,
        19, 8, 18, 1, 10, 1, 1, 17, 1, 8, 9, 10, 18, 19, 7, 9, 8, 1, 29, 17, 9, 10, 17, 7, 9, 8, 10, 1, 8, 10, 8, 10, 1, 17, 7, 7, 10, 7, 1, 7, 10, 8, 1, 8, 1, 1, 7, 1, 17, 1, 1, 8, 8, 1, 9, 7, 1, 7, 17, 8,
        7, 7, 17, 19, 9, 7, 30, 10, 17, 1, 18, 19, 27, 28, 27, 7, 1, 10, 9, 9, 8, 7, 17, 7, 10, 10, 1, 10, 9, 17, 1, 8, 7, 1, 9, 10, 17, 9, 7, 10, 1, 7, 17, 1, 7, 17, 8, 20, 8, 17, 7, 8, 7, 8, 1, 8, 9, 7, 9, 1,
        8, 19, 18, 9, 8, 9, 17, 10, 17, 17, 1, 10, 18, 9, 8, 8, 1, 8, 10, 17, 1, 10, 17, 8, 7, 1, 10, 17, 17, 17, 37, 10, 10, 8, 17, 8, 30, 9, 9, 1, 8, 1, 10, 1, 10, 1, 8, 17, 1, 9, 8, 1, 9, 7, 7, 17, 1, 8, 8, 17,
        10, 17, 8, 7, 7, 1, 1, 8, 17, 7, 9, 1, 7, 27, 10, 10, 17, 1, 9, 29, 17, 10, 1, 7, 17, 1, 7, 8, 10, 17, 17, 9, 8, 1, 10, 1, 9, 1, 8, 1, 1, 10, 10, 10, 17, 9, 1, 7, 9, 1, 10, 9, 1, 9, 1, 8, 17, 8, 1, 7,
        7, 8, 1, 8, 8, 7, 1, 9, 8, 17, 19, 8, 10, 9, 7, 17, 7, 8, 8, 10, 1, 9, 17, 1, 9, 10, 17, 8, 9, 9, 9, 8, 30, 1, 8, 8, 1, 10, 1, 7, 7, 9, 1, 8, 10, 9, 8, 1, 7, 7, 17, 1, 8, 7, 8, 8, 8, 10, 9, 1,
        1, 7, 9, 8, 7, 9, 29, 1, 8, 10, 1, 8, 8, 9, 9, 7, 1, 10, 1, 1, 10, 9, 8, 1, 7, 1, 1, 17, 1, 7, 17, 8, 29, 7, 10, 8, 17, 10, 9, 9, 1, 10, 29, 1, 9, 9, 10, 7, 9, 1, 8, 7, 1, 8, 9, 8, 1, 9, 8, 9,
        29, 1, 7, 17, 9, 8, 9, 9, 10, 17, 17, 8, 8, 7, 1, 17, 9, 9, 10, 17, 7, 7, 1, 17, 7, 17, 8, 7, 9, 8, 8, 8, 10, 8, 9, 17, 17, 10, 10, 8, 1, 8, 8, 7, 8, 8, 17, 8, 1, 1, 1, 7, 1, 10, 7, 17, 7, 7, 1, 9,
        1, 1, 9, 9, 10, 8, 7, 17, 17, 1, 17, 7, 8, 20, 17, 10, 8, 10, 1, 9, 8, 10, 17, 1, 8, 8, 17, 1, 18, 9, 9, 7, 8, 10, 10, 7, 1, 1, 9, 9, 8, 7, 1, 9, 7, 17, 10, 8, 17, 1, 9, 1, 8, 9, 9, 17, 7, 7, 17, 10,
        17, 1, 1, 10, 7, 17, 9, 9, 8, 10, 1, 8, 27, 9, 9, 10, 10, 8, 1, 7, 9, 1, 1, 17, 8, 1, 9, 1, 8, 10, 7, 1, 8, 10, 8, 1, 7, 17, 17, 1, 9, 1, 1, 1, 9, 8, 17, 7, 1, 10, 8, 9, 1, 37, 29, 17, 17, 10, 1, 8,
        10, 8, 9, 9, 10, 1, 10, 10, 10, 10, 7, 9, 8, 10, 9, 9, 10, 10, 10, 7, 9, 9, 9, 9, 17, 8, 38, 7, 8, 9, 7, 7, 19, 9, 17, 7, 1, 7, 1, 9, 17, 1, 7, 7, 1, 8, 1, 10, 1, 7, 1, 17, 8, 9, 10, 9, 1, 1, 1, 1,
        18, 9, 8, 7, 17, 37, 17, 7, 1, 8, 10, 8, 17, 10, 7, 10, 9, 1, 8, 17, 10, 10, 1, 38, 1, 1, 7, 10, 18, 17, 17, 18, 9, 7, 17, 7, 9, 17, 8, 7, 1, 1, 1, 7, 28, 17, 8, 8, 17, 27, 9, 10, 7, 1, 9, 17, 1, 1, 1, 17,
        17, 1, 17, 10, 20, 7, 17, 1, 17, 7, 17, 10, 7, 8, 17, 9, 10, 8, 17, 1, 8, 1, 10, 17, 9, 9, 1, 1, 7, 1, 9, 7, 1, 7, 17, 17, 10, 7, 1, 10, 17, 7, 8, 17, 1, 9, 8, 28, 8, 10, 9, 9, 7, 10, 17, 1, 8, 10, 17, 10,
        7, 7, 27, 7, 8, 9, 17, 17, 1, 7, 8, 7, 9, 17, 10, 1, 1, 17, 10, 10, 37, 1, 1, 9, 1, 1, 8, 8, 7, 10, 10, 8, 7, 1, 9, 18, 29, 7, 1, 8, 27, 20, 28, 10, 19, 9, 20, 9, 9, 1, 8, 7, 9, 7, 1, 1, 9, 7, 1, 1,
        1, 20, 1, 7, 17, 7, 10, 17, 7, 8, 17, 9, 7, 8, 10, 9, 9, 10, 9, 10, 29, 10, 9, 1, 7, 17, 10, 1, 9, 8, 10, 10, 8, 8, 10, 1, 10, 17, 7, 18, 9, 7, 19, 9, 10, 27, 9, 10, 1, 28, 9, 17, 17, 10, 1, 1, 1, 10, 17, 17,
        17, 17, 9, 1, 17, 7, 9, 10, 10, 10, 9, 10, 9, 10, 1, 8, 1, 1, 8, 8, 8, 1, 9, 17, 7, 7, 1, 8, 9, 17, 8, 7, 17, 9, 10, 8, 9, 9, 17, 9, 20, 1, 17, 10, 8, 8, 10, 1, 9, 17, 8, 8, 17, 7, 9, 1, 17, 1, 10, 10,
        10, 1, 9, 17, 1, 7, 8, 1, 17, 1, 7, 10, 10, 7, 10, 10, 17, 1, 8, 1, 17, 30, 1, 7, 1, 9, 1, 9, 1, 7, 8, 8, 7, 8, 8, 30, 1, 9, 1, 17, 8, 8, 9, 10, 10, 9, 1, 1, 7, 9, 10, 1, 10, 7, 17, 1, 7, 1, 1, 7,
        27, 10, 10, 17, 1, 7, 7, 1, 37, 1, 17, 7, 1, 8, 7, 8, 9, 1, 10, 7, 17, 17, 1, 10, 1, 10, 9, 1, 8, 7, 10, 8, 1, 1, 1, 29, 17, 7, 1, 9, 8, 8, 10, 37, 10, 8, 1, 8, 7, 1, 10, 1, 7, 8, 17, 1, 7, 10, 9, 7
      }
    },
    {
      type = "tilelayer",
      x = 0,
      y = 0,
      width = 60,
      height = 40,
      id = 4,
      name = "groundL2",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      encoding = "lua",
      data = {
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        367, 415, 343, 367, 319, 343, 295, 367, 415, 367, 415, 295, 367, 415, 391, 295, 391, 319, 391, 367, 319, 343, 319, 295, 319, 343, 415, 391, 295, 391, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        199, 175, 247, 199, 223, 103, 175, 103, 247, 103, 247, 271, 151, 103, 175, 247, 127, 103, 127, 175, 175, 223, 103, 127, 151, 103, 127, 271, 175, 247, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        127, 247, 175, 127, 151, 151, 103, 103, 199, 151, 199, 103, 127, 247, 175, 151, 103, 223, 127, 223, 127, 223, 271, 175, 247, 175, 103, 247, 223, 103, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        247, 127, 175, 175, 271, 199, 223, 127, 199, 199, 127, 103, 103, 247, 247, 271, 223, 175, 127, 247, 175, 127, 247, 223, 223, 151, 199, 151, 199, 103, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        103, 151, 199, 151, 127, 151, 103, 103, 103, 271, 175, 247, 199, 103, 223, 199, 151, 271, 199, 151, 127, 199, 127, 127, 247, 271, 151, 247, 151, 199, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        271, 223, 127, 103, 199, 151, 151, 127, 151, 175, 103, 175, 151, 271, 271, 247, 127, 151, 271, 199, 127, 103, 247, 199, 127, 199, 127, 175, 151, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        127, 271, 271, 103, 271, 103, 103, 223, 175, 271, 175, 223, 271, 175, 103, 127, 103, 247, 247, 127, 127, 175, 103, 151, 127, 127, 103, 223, 271, 271, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        103, 127, 223, 127, 223, 103, 271, 271, 151, 247, 271, 151, 127, 223, 175, 271, 151, 175, 175, 127, 127, 103, 127, 127, 127, 223, 127, 103, 271, 175, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        223, 127, 175, 103, 199, 175, 103, 271, 199, 103, 127, 247, 103, 199, 271, 223, 175, 103, 199, 151, 199, 103, 151, 223, 247, 103, 199, 127, 103, 223, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        271, 175, 247, 223, 271, 223, 247, 247, 175, 127, 199, 199, 271, 271, 271, 271, 247, 151, 223, 247, 103, 223, 127, 151, 223, 103, 175, 175, 223, 151, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
      }
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 5,
      name = "water",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {
        ["collidableSwim"] = true
      },
      objects = {
        {
          id = 2,
          name = "",
          type = "",
          shape = "rectangle",
          x = 0,
          y = 155,
          width = 480,
          height = 149,
          rotation = 0,
          visible = true,
          properties = {}
        }
      }
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 6,
      name = "trees",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {},
      objects = {
        {
          id = 3,
          name = "",
          type = "",
          shape = "rectangle",
          x = 100,
          y = 66,
          width = 48,
          height = 64,
          rotation = 0,
          gid = 101,
          visible = true,
          properties = {}
        },
        {
          id = 4,
          name = "",
          type = "",
          shape = "rectangle",
          x = 196,
          y = 78,
          width = 48,
          height = 64,
          rotation = 0,
          gid = 102,
          visible = true,
          properties = {}
        },
        {
          id = 5,
          name = "",
          type = "",
          shape = "rectangle",
          x = 306,
          y = 102,
          width = 48,
          height = 64,
          rotation = 0,
          gid = 101,
          visible = true,
          properties = {}
        },
        {
          id = 6,
          name = "",
          type = "",
          shape = "rectangle",
          x = 414,
          y = 72,
          width = 48,
          height = 64,
          rotation = 0,
          gid = 102,
          visible = true,
          properties = {}
        },
        {
          id = 7,
          name = "",
          type = "",
          shape = "rectangle",
          x = 36,
          y = 142,
          width = 48,
          height = 64,
          rotation = 0,
          gid = 102,
          visible = true,
          properties = {}
        }
      }
    },
    {
      type = "objectgroup",
      draworder = "topdown",
      id = 7,
      name = "wall",
      class = "",
      visible = true,
      opacity = 1,
      offsetx = 0,
      offsety = 0,
      parallaxx = 1,
      parallaxy = 1,
      properties = {
        ["collidable"] = true
      },
      objects = {
        {
          id = 8,
          name = "save",
          type = "",
          shape = "point",
          x = 59.5,
          y = 54,
          width = 0,
          height = 0,
          rotation = 0,
          visible = true,
          properties = {}
        },
        {
          id = 9,
          name = "savestone",
          type = "",
          shape = "rectangle",
          x = 46,
          y = 66,
          width = 24,
          height = 6,
          rotation = 0,
          visible = true,
          properties = {}
        }
      }
    }
  }
}
