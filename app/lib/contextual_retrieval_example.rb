puts "Init contextual_retrieval_example.rb"


def contextual_retrieval(doc_content:, chunk:, previous_chunks:, text_index:)
  contextual_retrieval_prompt = %(
    The document is an article.

    <document>
    #{doc_content}
    </document>

    Here is the chunk we want to situate within the whole document. The chunk number is #{text_index}.

    <chunk>
    #{chunk}
    </chunk>

    These are the two previous chunks of the document to help you understand the context of the current chunk.

    <previous_chunks>
    #{previous_chunks}
    </previous_chunks>

    Please give a short succinct context to situate this <chunk> within the overall document for the purposes of improving search retrieval of the chunk.
    Answer only with the succinct context and nothing else.
  )

  chat.ask(contextual_retrieval_prompt).content
end

def chat
  @chat ||= RubyLLM.chat
end

# == Start here

# Start fresh
Chunk.destroy_all

document = File.read("app/lib/document.txt")

splitter = Baran::CharacterTextSplitter.new(chunk_size: 500, chunk_overlap: 50)
chunks = splitter.chunks(document)

chunks.each.with_index(1) do |chunk, index|
  previous_chunks = chunks[0...index].last(2).map { it[:text] }.join("\n\n")
  chunk_index = "#{index} out of #{chunks.size}"

  context = contextual_retrieval(doc_content: document, chunk: chunk[:text],
                                 previous_chunks: previous_chunks, text_index: chunk_index)

  contextualized_chunk = "#{context}\n\n#{chunk[:text]}"

  embedding = RubyLLM.embed(contextualized_chunk)
  Chunk.create!(content: contextualized_chunk, embedding: embedding.vectors)
end

puts "🎉"
