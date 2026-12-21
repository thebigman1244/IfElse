#include "calculator.h"

#include <cerrno>
#include <cctype>
#include <cmath>
#include <cstdlib>
#include <iomanip>
#include <sstream>

namespace ifelse {
namespace {

class Parser {
public:
    explicit Parser(const std::string& text) : text_(text) {}

    double parse()
    {
        double value = expression();
        skip();
        if (error_.empty() && position_ != text_.size()) {
            fail("unexpected input");
        }
        return value;
    }

    const std::string& error() const
    {
        return error_;
    }

private:
    const std::string& text_;
    std::size_t position_ = 0;
    std::string error_;

    void skip()
    {
        while (position_ < text_.size() &&
               (text_[position_] == ' ' || text_[position_] == '\t')) {
            ++position_;
        }
    }

    bool take(char character)
    {
        skip();
        if (position_ < text_.size() && text_[position_] == character) {
            ++position_;
            return true;
        }
        return false;
    }

    void fail(const std::string& message)
    {
        if (error_.empty()) {
            error_ = message;
        }
    }

    double expression()
    {
        double value = term();
        while (error_.empty()) {
            if (take('+')) {
                value += term();
            } else if (take('-')) {
                value -= term();
            } else {
                break;
            }
        }
        return value;
    }

    double term()
    {
        double value = factor();
        while (error_.empty()) {
            if (take('*')) {
                value *= factor();
            } else if (take('/')) {
                double divisor = factor();
                if (divisor == 0) {
                    fail("division by zero");
                } else {
                    value /= divisor;
                }
            } else if (take('%')) {
                double divisor = factor();
                if (divisor == 0) {
                    fail("modulo by zero");
                } else {
                    value = std::fmod(value, divisor);
                }
            } else {
                break;
            }
        }
        return value;
    }

    double factor()
    {
        skip();
        if (take('+')) {
            return factor();
        }
        if (take('-')) {
            return -factor();
        }
        if (take('(')) {
            double value = expression();
            if (!take(')')) {
                fail("missing closing parenthesis");
            }
            return value;
        }

        skip();
        std::size_t start = position_;
        if (start >= text_.size() ||
            !(std::isdigit(static_cast<unsigned char>(text_[start])) || text_[start] == '.')) {
            fail("expected a number");
            return 0;
        }
        const char* begin = text_.c_str() + start;
        char* end = nullptr;
        errno = 0;
        double value = std::strtod(begin, &end);
        if (end == begin || errno == ERANGE) {
            fail("invalid number");
            return 0;
        }
        position_ = static_cast<std::size_t>(end - text_.c_str());
        return value;
    }
};

}

std::string evaluate(const std::string& expression, std::string& error)
{
    error.clear();
    Parser parser(expression);
    double value = parser.parse();
    if (!parser.error().empty()) {
        error = parser.error();
        return {};
    }
    if (!std::isfinite(value)) {
        error = "non-finite result";
        return {};
    }
    if (value == 0) {
        value = 0;
    }

    std::ostringstream output;
    double rounded = std::round(value);
    if (std::fabs(value - rounded) < 1e-9 && std::fabs(value) < 9e15) {
        output << std::fixed << std::setprecision(0) << rounded;
    } else {
        output << std::setprecision(12) << value;
    }
    return output.str();
}

}
