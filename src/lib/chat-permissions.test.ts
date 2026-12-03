import { strictEqual } from "node:assert";
import { canDeleteChatMessage } from "./chat-permissions";

strictEqual(canDeleteChatMessage("sender-1", "sender-1"), true);
strictEqual(canDeleteChatMessage("sender-1", "sender-2"), false);
strictEqual(canDeleteChatMessage("sender-1", null), false);