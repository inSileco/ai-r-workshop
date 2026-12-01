# Draws the QR codes shown on the slides, in the inSileco colours.
# Run from the repository root: Rscript slides/img/make_qr.R

qr_svg <- function(url, file) {
  qrcode::generate_svg(
    qrcode::qr_code(url, ecl = "M"),
    filename = file,
    size = 300,
    foreground = "#07485E",
    background = "#CEEE60",
    show = FALSE
  )
}

# Feedback form, shown on the wrap-up slide of Day 2
qr_svg("https://tally.so/r/Dqzd65", "slides/img/qr-feedback.svg")
