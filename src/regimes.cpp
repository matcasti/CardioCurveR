// Change point and regime detection used by detect_regimes():
// PELT (Killick, Fearnhead & Eckley, 2012) with Gaussian costs, and the
// forward-backward and Viterbi recursions of a Gaussian hidden Markov model
// (Rabiner, 1989).
#include <Rcpp.h>
#include <cmath>
#include <vector>
#include <limits>
#include <algorithm>
using namespace Rcpp;

// Gaussian segment cost on y[s, t) from cumulative sums.
// type 0: change in mean with known variance sigma2; type 1: change in mean
// and variance (negative log-likelihood up to constants).
static inline double seg_cost(const std::vector<long double>& S1,
                              const std::vector<long double>& S2,
                              int s, int t, int type, double sigma2, double vfloor) {
  long double n = (long double)(t - s);
  long double a = S1[t] - S1[s];
  long double b = S2[t] - S2[s];
  long double rss = b - a * a / n;
  if (rss < 0) rss = 0;
  if (type == 0) return (double)(rss / sigma2);
  long double v = rss / n;
  if (v < vfloor) v = vfloor;
  return (double)(n * std::log(v));
}

// Segments must hold at least `minbeats` beats and last at least `minlen`
// seconds, measured on the boundary times `tb` (length n + 1).
// [[Rcpp::export]]
IntegerVector regimes_pelt_cpp(NumericVector y, NumericVector tb, double minlen, int minbeats,
                               double pen, int type, double sigma2, double vfloor) {
  int n = y.size();
  std::vector<long double> S1(n + 1, 0.0L), S2(n + 1, 0.0L);
  for (int i = 0; i < n; ++i) {
    S1[i + 1] = S1[i] + y[i];
    S2[i + 1] = S2[i] + (long double)y[i] * y[i];
  }
  const double inf = std::numeric_limits<double>::infinity();
  std::vector<double> F(n + 1, inf);
  std::vector<int> last(n + 1, 0);
  F[0] = -pen;
  std::vector<int> cand;
  std::vector<double> val;
  int next = 0;
  for (int t = 1; t <= n; ++t) {
    while (next < t && t - next >= minbeats && tb[t] - tb[next] >= minlen) {
      if (next == 0 || std::isfinite(F[next])) cand.push_back(next);
      ++next;
    }
    if (cand.empty()) continue;
    val.assign(cand.size(), inf);
    double best = inf; int arg = 0;
    for (size_t j = 0; j < cand.size(); ++j) {
      int s = cand[j];
      val[j] = F[s] + seg_cost(S1, S2, s, t, type, sigma2, vfloor);
      if (val[j] + pen < best) { best = val[j] + pen; arg = s; }
    }
    F[t] = best; last[t] = arg;
    // Prune candidates that can never be optimal again (K = 0).
    std::vector<int> keep;
    keep.reserve(cand.size());
    for (size_t j = 0; j < cand.size(); ++j) if (val[j] <= best) keep.push_back(cand[j]);
    cand.swap(keep);
    if ((t & 1023) == 0) Rcpp::checkUserInterrupt();
  }
  if (!std::isfinite(F[n])) return IntegerVector(0);
  std::vector<int> cps;
  int t = n;
  while (t > 0) {
    int s = last[t];
    if (s > 0) cps.push_back(s);
    t = s;
  }
  std::reverse(cps.begin(), cps.end());
  return wrap(cps);
}

static inline double logsumexp(const double* v, int k) {
  double m = -std::numeric_limits<double>::infinity();
  for (int i = 0; i < k; ++i) if (v[i] > m) m = v[i];
  if (!std::isfinite(m)) return m;
  double s = 0;
  for (int i = 0; i < k; ++i) s += std::exp(v[i] - m);
  return m + std::log(s);
}

// [[Rcpp::export]]
List regimes_hmm_fb_cpp(NumericMatrix logB, NumericMatrix logA, NumericVector logpi) {
  int n = logB.nrow(), K = logB.ncol();
  NumericMatrix la(n, K), lb(n, K), gamma(n, K);
  NumericMatrix xi(K, K);
  std::vector<double> tmp(K), tmp2(K * K);
  for (int k = 0; k < K; ++k) la(0, k) = logpi[k] + logB(0, k);
  for (int t = 1; t < n; ++t)
    for (int k = 0; k < K; ++k) {
      for (int j = 0; j < K; ++j) tmp[j] = la(t - 1, j) + logA(j, k);
      la(t, k) = logsumexp(tmp.data(), K) + logB(t, k);
    }
  for (int k = 0; k < K; ++k) lb(n - 1, k) = 0;
  for (int t = n - 2; t >= 0; --t)
    for (int j = 0; j < K; ++j) {
      for (int k = 0; k < K; ++k) tmp[k] = logA(j, k) + logB(t + 1, k) + lb(t + 1, k);
      lb(t, j) = logsumexp(tmp.data(), K);
    }
  for (int k = 0; k < K; ++k) tmp[k] = la(n - 1, k);
  double ll = logsumexp(tmp.data(), K);
  for (int t = 0; t < n; ++t)
    for (int k = 0; k < K; ++k) gamma(t, k) = std::exp(la(t, k) + lb(t, k) - ll);
  for (int t = 0; t < n - 1; ++t)
    for (int j = 0; j < K; ++j)
      for (int k = 0; k < K; ++k)
        xi(j, k) += std::exp(la(t, j) + logA(j, k) + logB(t + 1, k) + lb(t + 1, k) - ll);
  return List::create(_["gamma"] = gamma, _["xi"] = xi, _["loglik"] = ll);
}

// [[Rcpp::export]]
IntegerVector regimes_viterbi_cpp(NumericMatrix logB, NumericMatrix logA, NumericVector logpi) {
  int n = logB.nrow(), K = logB.ncol();
  NumericMatrix d(n, K);
  IntegerMatrix bp(n, K);
  for (int k = 0; k < K; ++k) d(0, k) = logpi[k] + logB(0, k);
  for (int t = 1; t < n; ++t)
    for (int k = 0; k < K; ++k) {
      double best = -std::numeric_limits<double>::infinity(); int arg = 0;
      for (int j = 0; j < K; ++j) {
        double v = d(t - 1, j) + logA(j, k);
        if (v > best) { best = v; arg = j; }
      }
      d(t, k) = best + logB(t, k); bp(t, k) = arg;
    }
  IntegerVector path(n);
  double best = -std::numeric_limits<double>::infinity(); int arg = 0;
  for (int k = 0; k < K; ++k) if (d(n - 1, k) > best) { best = d(n - 1, k); arg = k; }
  path[n - 1] = arg;
  for (int t = n - 1; t > 0; --t) path[t - 1] = bp(t, path[t]);
  for (int t = 0; t < n; ++t) path[t] += 1;
  return path;
}
