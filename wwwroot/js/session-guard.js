(function () {
  var PING_MS = 5 * 60 * 1000;
  var redirecting = false;

  function goLogin(loginUrl) {
    if (redirecting) return;
    redirecting = true;
    alert("Session หมดอายุ กรุณา login ใหม่ \nYour session has expired. Please sign in again.");
    // AuthenUrl already carries urlparam=<site root>, so the user lands on the home page after login.
    if (!loginUrl) { location.href = "/"; return; }
    location.href = loginUrl;
  }

  function ping() {
    if (redirecting) return;
    fetch("/Auth/Ping", { credentials: "same-origin", cache: "no-store" })
      .then(function (r) {
        if (r.status === 401) return r.json().then(function (d) { goLogin(d.loginUrl); });
      })
      .catch(function () { /* network blip: try again next tick */ });
  }

  window.addEventListener("load", function () {
    if (window.jQuery) {
      window.jQuery(document).ajaxError(function (e, xhr) {
        if (xhr.status === 401 && xhr.responseJSON && xhr.responseJSON.sessionExpired) {
          goLogin(xhr.responseJSON.loginUrl);
        }
      });
    }
    setInterval(ping, PING_MS);
    document.addEventListener("visibilitychange", function () {
      if (document.visibilityState === "visible") ping();
    });
  });
})();
