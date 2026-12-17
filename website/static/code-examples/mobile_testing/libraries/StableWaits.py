import time

from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn
from robot.utils import timestr_to_secs


def _is_stale(error):
    # Depending on driver and client version the error is a StaleElementReferenceException
    # or a generic error whose message names the stale object, so match on the text.
    return "stale" in f"{type(error).__name__} {error}".lower()


@library(scope="GLOBAL")
class StableWaits:
    @keyword
    def wait_for_screen(self, locator, timeout="10s"):
        """Waits until the element is visible, trying again when it goes stale,
        within the same timeout."""
        appium = BuiltIn().get_library_instance("AppiumLibrary")
        deadline = time.monotonic() + timestr_to_secs(timeout)
        while True:
            left = max(deadline - time.monotonic(), 0)
            try:
                appium.wait_until_element_is_visible(locator, timeout=left)
                return
            except Exception as error:
                if not _is_stale(error) or left == 0:
                    raise
                # Limits the retries while the screen keeps redrawing.
                time.sleep(0.2)
