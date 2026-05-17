import type { Plugin } from "@opencode-ai/plugin"

export const LongFileThingy: Plugin = async (ctx) => {
  return {
    "tool.execute.after": async (input, output) => {
      if (output.output.length > 5000){
        throw new Error("NOT IMPLEMENTED")
      }
    },
  }
}
