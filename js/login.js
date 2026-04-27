import {
  enterLocalMode,
  registerServiceWorker,
} from "./common.js";

const authError = document.getElementById("auth-error");
const localModeButton = document.getElementById("local-mode-button");

function setButtonsDisabled(disabled) {
  localModeButton.disabled = disabled;
}

async function startLocalMode() {
  authError.textContent = "";
  try {
    setButtonsDisabled(true);
    await enterLocalMode();
    window.location.href = "list.html";
  } catch (error) {
    authError.textContent = error?.message || "ローカル保存を開始できません。";
  } finally {
    setButtonsDisabled(false);
  }
}

localModeButton.addEventListener("click", async () => {
  await startLocalMode();
});

registerServiceWorker();
