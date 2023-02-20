module Route.NewsLetter exposing (ActionData, Data, route, RouteParams, Msg, Model)

{-|

@docs ActionData, Data, route, RouteParams, Msg, Model

-}

import BackendTask
import Effect
import ErrorPage
import FatalError
import Form
import Form.Validation
import Head
import Html
import Pages.Msg
import Pages.PageUrl
import Path
import Platform.Sub
import RouteBuilder
import Server.Request
import Server.Response
import Shared
import View


type alias Model =
    {}


type alias Msg =
    ()


type alias RouteParams =
    {}


route : RouteBuilder.StatefulRoute RouteParams Data ActionData Model Msg
route =
    RouteBuilder.serverRender
        { data = data
        , action = action
        , head = head
        }
        |> RouteBuilder.buildNoState { view = view }


type alias Data =
    {}


type alias ActionData =
    {}


data :
    RouteParams
    ->
        Server.Request.Parser
            (BackendTask.BackendTask
                FatalError.FatalError
                (Server.Response.Response Data ErrorPage.ErrorPage)
            )
data routeParams =
    Server.Response.render {}
        |> BackendTask.succeed
        |> Server.Request.succeed


head : RouteBuilder.StaticPayload Data ActionData RouteParams -> List Head.Tag
head app =
    []


view :
    Maybe Pages.PageUrl.PageUrl
    -> Shared.Model
    -> RouteBuilder.StaticPayload Data ActionData RouteParams
    -> View.View (Pages.Msg.Msg Msg)
view maybeUrl sharedModel app =
    { title = "NewsLetter"
    , body =
        [ Html.h2
            []
            [ Html.text "New Page" ]
        , formView app
        ]
    }


formView : RouteBuilder.StaticPayload Data ActionData RouteParams -> Html.Html msg
formView app =
    Form.toDynamicTransition "formview?" newsletterForm
        |> Form.renderHtml [] (\_ -> Nothing) app ()


newsletterForm :
    Form.Form
        error
        { combine : Form.Validation.Validation error parsed field constraints
        , view : Form.Context error data -> view
        }
        data
newsletterForm =
    Form.init what


what :
    { combine : Form.Validation.Validation error parsed field constraints
    , view : Form.Context error data -> view
    }
what =
    { combine = Form.Validation.global

    -- Form.Validation.Validation error parsed field constraints
    , view = 2

    -- Context error data -> view
    }


action :
    RouteParams
    ->
        Server.Request.Parser
            (BackendTask.BackendTask
                FatalError.FatalError
                (Server.Response.Response ActionData ErrorPage.ErrorPage)
            )
action routeParams =
    Server.Response.render {}
        |> BackendTask.succeed
        |> Server.Request.succeed
