class Chunk < ApplicationRecord
  # https://github.com/ankane/neighbor?tab=readme-ov-file#dimensions-2
  # https://github.com/ankane/neighbor?tab=readme-ov-file#binary-vectors-3
  has_neighbors :embedding, dimensions: 1536
end
